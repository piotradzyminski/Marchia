class_name NavigationService
extends RefCounted

const MAX_PENDING := 256
const PATHS_PER_TICK := 4
const BUDGET_USEC := 1000
const AGE_TICKS := 30

class Request:
	var id: int
	var agent_id: int
	var start: Vector2
	var goal: Vector2
	var priority: int
	var submitted: int
	var status: StringName = &"pending"
	var waypoints := PackedVector2Array()
	var nav_revision := -1


var nav_revision := 0
var last_cost_usec := 0
var _origin: Vector2
var _grid := AStarGrid2D.new()
var _footprints: Dictionary[int, Array] = {}
var _coverage: Dictionary[Vector2i, int] = {}
var _pending: Array[Request] = []
var _next_id := 1
var _tick := 0


func _init(bounds: Rect2i) -> void:
	_origin = Vector2(bounds.position)
	_grid.region = Rect2i(Vector2i.ZERO, bounds.size)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()


func world_to_cell(point: Vector2) -> Vector2i:
	return Vector2i((point - _origin).floor())


func cell_to_world(cell: Vector2i) -> Vector2:
	return _origin + Vector2(cell) + Vector2.ONE * 0.5


func _free(cell: Vector2i) -> bool:
	return _grid.region.has_point(cell) and not _grid.is_point_solid(cell)


func contains_cell(cell: Vector2i) -> bool:
	return _grid.region.has_point(cell)


# Four-way reachability matches the grid's no-corner-cutting connectivity.
# Never toggle live solids or consume path requests during a building preview.
func connected_after_block(start: Vector2i, goals: Array[Vector2i], cells: Array[Vector2i]) -> bool:
	var seen: Dictionary[Vector2i, bool] = {}
	for cell in cells:
		seen[cell] = true
	if seen.has(start) or not _free(start):
		return false
	var remaining: Dictionary[Vector2i, bool] = {}
	for goal in goals:
		remaining[goal] = true
	var queue: Array[Vector2i] = [start]
	seen[start] = true
	var cursor := 0
	while cursor < queue.size():
		var current := queue[cursor]
		cursor += 1
		remaining.erase(current)
		if remaining.is_empty():
			return true
		for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var neighbor := current + offset
			if not seen.has(neighbor) and _free(neighbor):
				seen[neighbor] = true
				queue.append(neighbor)
	return false


func is_walkable(point: Vector2, radius: float = 0.0) -> bool:
	if not point.is_finite() or not is_finite(radius) or radius < 0:
		return false
	var local := point - _origin
	var size := Vector2(_grid.region.size)
	if local.x < radius or local.y < radius or local.x + radius > size.x or local.y + radius > size.y:
		return false
	if not _free(world_to_cell(point)):
		return false
	for x in range(floori(local.x - radius), ceili(local.x + radius)):
		for y in range(floori(local.y - radius), ceili(local.y + radius)):
			var cell := Vector2i(x, y)
			if not _free(cell):
				var corner := Vector2(cell)
				if local.distance_squared_to(local.clamp(corner, corner + Vector2.ONE)) < radius * radius:
					return false
	return true


func segment_clear(start: Vector2, end: Vector2, radius: float) -> bool:
	if not is_walkable(start, radius) or not is_walkable(end, radius):
		return false
	var low := world_to_cell(start.min(end) - Vector2.ONE * radius)
	var high := world_to_cell(start.max(end) + Vector2.ONE * radius)
	for x in range(low.x, high.x + 1):
		for y in range(low.y, high.y + 1):
			var cell := Vector2i(x, y)
			if _free(cell):
				continue
			var corner := cell_to_world(cell) - Vector2.ONE * 0.5
			var vertex := corner
			for edge: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
				var pair := Geometry2D.get_closest_points_between_segments(start, end, vertex, vertex + edge)
				if pair[0].distance_squared_to(pair[1]) < radius * radius:
					return false
				vertex += edge
	return true


# Replacing one footprint must not open a cell still covered by another.
func set_footprint(id: int, cells: Array[Vector2i], blocked: bool = true) -> bool:
	if id == 0:
		return false
	var next: Dictionary[Vector2i, bool] = {}
	if blocked:
		for cell in cells:
			if not _grid.region.has_point(cell):
				return false
			next[cell] = true
	var previous: Array = _footprints.get(id, [])
	var changed := false
	for cell: Vector2i in previous:
		if next.has(cell):
			next[cell] = false
			continue
		_coverage[cell] -= 1
		if _coverage[cell] == 0:
			_coverage.erase(cell)
			_grid.set_point_solid(cell, false)
			changed = true
	for cell in next:
		if next[cell]:
			_coverage[cell] = _coverage.get(cell, 0) + 1
			if _coverage[cell] == 1:
				_grid.set_point_solid(cell, true)
				changed = true
	if next.is_empty():
		_footprints.erase(id)
	else:
		_footprints[id] = next.keys()
	if changed:
		nav_revision += 1
	return true


func request_path(agent_id: int, start: Vector2, goal: Vector2, priority: int = 0) -> Request:
	var request := Request.new()
	request.id = _next_id
	_next_id += 1
	request.agent_id = agent_id
	request.start = start
	request.goal = goal
	request.priority = clampi(priority, 0, 1)
	request.submitted = _tick
	if agent_id <= 0 or not start.is_finite() or not goal.is_finite():
		request.status = &"invalid_request"
	elif _pending.size() >= MAX_PENDING:
		request.status = &"queue_full"
	else:
		_pending.append(request)
	return request


func cancel_request(id: int) -> bool:
	for i in _pending.size():
		if _pending[i].id == id:
			_pending[i].status = &"cancelled"
			_pending.remove_at(i)
			return true
	return false


func pending_count() -> int:
	return _pending.size()


func process_tick() -> void:
	_tick += 1
	last_cost_usec = 0
	if _pending.is_empty():
		return
	var started := Time.get_ticks_usec()
	for i in mini(PATHS_PER_TICK, _pending.size()):
		var best := 0
		for j in range(1, _pending.size()):
			if _score(_pending[j]) > _score(_pending[best]):
				best = j
		_solve(_pending.pop_at(best))
		last_cost_usec = Time.get_ticks_usec() - started
		if last_cost_usec >= BUDGET_USEC:
			break


func _score(request: Request) -> int:
	return request.priority * AGE_TICKS + _tick - request.submitted


func _solve(request: Request) -> void:
	request.nav_revision = nav_revision
	if not is_walkable(request.start) or not is_walkable(request.goal):
		request.status = &"no_path"
		return
	var start := world_to_cell(request.start)
	var goal := world_to_cell(request.goal)
	var cells := _grid.get_id_path(start, goal, false)
	if cells.is_empty() or cells[-1] != goal:
		request.status = &"no_path"
		return
	for cell in cells:
		request.waypoints.append(cell_to_world(cell))
	request.status = &"ok"


func path_valid(request: Request) -> bool:
	if request.status != &"ok":
		return false
	if request.nav_revision == nav_revision:
		return true
	var previous := world_to_cell(request.start)
	for point in request.waypoints:
		var cell := world_to_cell(point)
		if not _free(cell):
			return false
		if previous.x != cell.x and previous.y != cell.y:
			if not _free(Vector2i(previous.x, cell.y)) or not _free(Vector2i(cell.x, previous.y)):
				return false
		previous = cell
	request.nav_revision = nav_revision
	return true
