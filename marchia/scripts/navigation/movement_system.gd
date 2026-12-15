class_name MovementSystem
extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const RADIUS := 0.3
const SPEED := 2.4
const BUCKET := 2.0
const MAX_RETRIES := 2

class Travel:
	var detour := PackedVector2Array()
	var tried_detour := false
	var path: Nav.Request
	var index := 0
	var best := INF
	var stalled := 0
	var retries := 0
	var ready := false
	var gates: Array[Vector2i] = []
	var reserved := false
	var waiting_for := 0


var _world: State
var _nav: Nav
var _active: Dictionary[int, Travel] = {}
var _bins: Dictionary[Vector2i, Array] = {}
var _reservations: Dictionary[Vector2i, int] = {}
var _step_length: float
var _stall_ticks: int
var _detour_tick := -1
var _march_speed_factors: Dictionary[int, float] = {}


func _init(world: State, nav: Nav, hz: int) -> void:
	_world = world
	_nav = nav
	_step_length = SPEED / hz
	_stall_ticks = 2 * hz


func cancel(id: int) -> void:
	if _active.has(id):
		_release(_active[id])
		_nav.cancel_request(_active[id].path.id)
		_active.erase(id)


func path_for(id: int) -> Nav.Request:
	if not _active.has(id):
		return null
	var path := _active[id].path
	if path.status == &"ok" and not _nav.path_valid(path):
		path.status = &"invalidated"
		path.waypoints.clear()
	return path


func begin(unit: State.CharacterState) -> void:
	var trip := Travel.new()
	var goal := unit.order_queue[0].target_position
	var priority := 0 if unit.order_queue[0].job_id != 0 else 1
	trip.path = _nav.request_path(unit.id, unit.position_xz, goal, priority)
	unit.movement_status = &"planning"
	_active[unit.id] = trip


func destinations(goal: Vector2, count: int) -> Array[Vector2]:
	var result: Array[Vector2] = []
	if not _nav.is_walkable(goal, RADIUS):
		return result
	var cells: Array[Vector2i] = [_nav.world_to_cell(goal)]
	var seen := {cells[0]: true}
	var cursor := 0
	while cursor < cells.size() and result.size() < count:
		var cell := cells[cursor]
		cursor += 1
		result.append(_nav.cell_to_world(cell))
		for offset: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var neighbor := cell + offset
			if not seen.has(neighbor) and _nav.is_walkable(_nav.cell_to_world(neighbor), RADIUS):
				seen[neighbor] = true
				cells.append(neighbor)
	result.reverse()
	return result


func _finish(unit: State.CharacterState, status: StringName) -> void:
	cancel(unit.id)
	unit.movement_status = status
	unit.order_queue.pop_front()
	if not unit.order_queue.is_empty():
		begin(unit)


func _retry(unit: State.CharacterState, trip: Travel) -> void:
	if trip.retries >= MAX_RETRIES:
		_finish(unit, &"blocked")
		return
	cancel(unit.id)
	begin(unit)
	_active[unit.id].retries = trip.retries + 1


func _release(trip: Travel) -> void:
	if trip.reserved:
		for cell in trip.gates:
			_reservations.erase(cell)
		trip.reserved = false


func _find_gates(trip: Travel) -> void:
	for point in trip.path.waypoints:
		for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			if not _nav.is_walkable(point + axis) and not _nav.is_walkable(point - axis):
				trip.gates.append(_nav.world_to_cell(point))
				break


func _must_wait(trip: Travel, point: Vector2) -> bool:
	if trip.gates.is_empty():
		return false
	# Acquire all narrow cells atomically, avoiding circular waits between corridors.
	if trip.reserved:
		var exit_point := _nav.cell_to_world(trip.gates.back())
		var toward_goal := trip.path.goal - exit_point
		if (point - exit_point).dot(toward_goal.normalized()) > 1.0:
			_release(trip)
			trip.gates.clear()
		return false
	var distance := point.distance_to(_nav.cell_to_world(trip.gates.front()))
	if distance > 3.5:
		return false
	for cell in trip.gates:
		if _reservations.has(cell):
			# A new occupant means the queue advanced, not a failed route.
			if trip.waiting_for != _reservations[cell]:
				trip.waiting_for = _reservations[cell]
				trip.stalled = 0
			return true
	if distance > 2.4:
		return false
	for cell in trip.gates:
		_reservations[cell] = trip.path.agent_id
	trip.reserved = true
	return false


func _bucket(point: Vector2) -> Vector2i:
	return Vector2i((point / BUCKET).floor())


func _neighbors(unit: State.CharacterState) -> Array[State.CharacterState]:
	var result: Array[State.CharacterState] = []
	var bin := _bucket(unit.position_xz)
	for x in range(bin.x - 1, bin.x + 2):
		for y in range(bin.y - 1, bin.y + 2):
			for other: State.CharacterState in _bins.get(Vector2i(x, y), []):
				if other != unit and other.position_xz.distance_squared_to(unit.position_xz) < 1.0:
					result.append(other)
	return result


# Maintain collision clearance at a shared door without changing normal RTS movement.
func shared_access(unit: State.CharacterState, goal: Vector2) -> bool:
	var distance := unit.position_xz.distance_to(goal)
	if distance > 1.0 or not _nav.segment_clear(unit.position_xz, goal, RADIUS):
		return false
	for other in _neighbors(unit):
		if other.position_xz.distance_to(goal) >= distance:
			continue
		var closest := Geometry2D.get_closest_point_to_segment(other.position_xz, unit.position_xz, goal)
		if closest.distance_to(other.position_xz) < 2.0 * RADIUS:
			return true
	return false


func _can_step(start: Vector2, end: Vector2, nearby: Array[State.CharacterState]) -> bool:
	if not _nav.segment_clear(start, end, RADIUS):
		return false
	for other in nearby:
		var point := other.position_xz
		var closest := Geometry2D.get_closest_point_to_segment(point, start, end)
		if closest.distance_squared_to(point) < 4.0 * RADIUS * RADIUS:
			return false
	return true


func _stride(unit: State.CharacterState) -> float:
	var order := unit.order_queue[0]
	if order.formation_anchor.is_finite() and unit.squad_id == order.squad_id:
		var group := _world.squad(unit.squad_id)
		if group != null and order.squad_revision == group.revision:
			# Every member of a marching formation uses its slowest living member's AGI.
			# Compute once per group per simulation tick, not once per moved unit.
			if not _march_speed_factors.has(group.id):
				var slowest := unit.movement_multiplier()
				for id in group.member_ids:
					var member := _world.character(id)
					if member != null and member.alive:
						slowest = minf(slowest, member.movement_multiplier())
				_march_speed_factors[group.id] = slowest
			return _step_length * group.speed_factor * _march_speed_factors[group.id]
	return _step_length * unit.movement_multiplier()


func _move(unit: State.CharacterState, target: Vector2) -> void:
	var start := unit.position_xz
	var nearby := _neighbors(unit)
	var desired := start.move_toward(target, _stride(unit)) - start
	# Both agents prefer their own right when approaching head-on.
	for angle: float in [0.0, 0.65, 1.2, 1.65, -0.65, -1.2, -1.65]:
		var delta := desired.rotated(angle)
		var end := start + delta
		if _can_step(start, end, nearby):
			unit.position_xz = end
			unit.facing = delta.normalized()
			return


func _follow_anchor(unit: State.CharacterState, trip: Travel) -> bool:
	var order := unit.order_queue[0]
	if not order.formation_anchor.is_finite() or not trip.gates.is_empty():
		return false
	var group := _world.squad(unit.squad_id)
	if group == null or group.march_sequence != order.sequence or group.formation_state != &"moving":
		return false
	# Keep at most one step ahead while slower members wait for the path budget.
	var next := group.anchor_xz.move_toward(group.march_goal, _stride(unit))
	var target := group.slot_assignments[unit.id] + (next - group.anchor_xz)
	if unit.position_xz.distance_to(target) <= 0.001:
		return true
	if not _nav.segment_clear(unit.position_xz, target, RADIUS):
		return false
	var before := unit.position_xz
	_move(unit, target)
	if before == unit.position_xz:
		trip.stalled += 1
		if trip.stalled > _stall_ticks:
			_retry(unit, trip)
	else:
		trip.stalled = 0
	return true


# A completed row may block the last metres even when the terrain path is clear.
# Search a bounded local grid once per attempt, at most one member per tick.
func _detour(unit: State.CharacterState, trip: Travel, goal: Vector2, shared_door := false) -> void:
	_detour_tick = _world.tick
	trip.tried_detour = true
	var origin := unit.position_xz
	var bin := _bucket(origin)
	var obstacles: Array[State.CharacterState] = []
	for x in range(bin.x - 3, bin.x + 4):
		for y in range(bin.y - 3, bin.y + 4):
			for other: State.CharacterState in _bins.get(Vector2i(x, y), []):
				if other != unit and (other.order_queue.is_empty() or unit.order_queue[0].job_id != 0):
					obstacles.append(other)
	if obstacles.is_empty():
		return
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var parent := {Vector2i.ZERO: Vector2i.ZERO}
	var cursor := 0
	while cursor < queue.size():
		var cell := queue[cursor]
		cursor += 1
		var point := origin + Vector2(cell) * 0.4
		# Route to the existing shared service radius when the door itself is occupied.
		# JobSystem still verifies actual access before pickup, work or unloading.
		var approach := shared_door and cell != Vector2i.ZERO and point.distance_to(goal) <= 0.9 \
				and _nav.segment_clear(point, goal, RADIUS)
		if approach or _can_step(point, goal, obstacles):
			while cell != Vector2i.ZERO:
				trip.detour.append(origin + Vector2(cell) * 0.4)
				cell = parent[cell]
			trip.stalled = 0
			return
		for offset: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var neighbor := cell + offset
			if parent.has(neighbor):
				continue
			if absi(neighbor.x) > 10 or absi(neighbor.y) > 10:
				continue
			if _can_step(point, origin + Vector2(neighbor) * 0.4, obstacles):
				parent[neighbor] = cell
				queue.append(neighbor)


func _advance(unit: State.CharacterState, trip: Travel) -> void:
	var path := path_for(unit.id)
	if not unit.alive or unit.owner_id != unit.order_queue[0].issuer_id:
		cancel(unit.id)
		unit.order_queue.clear()
		unit.movement_status = &"not_alive" if not unit.alive else &"not_owned"
		return
	if path.status == &"pending":
		return
	if path.status == &"invalidated":
		_retry(unit, trip)
		return
	# Publish the path result for one tick before consuming it.
	if not trip.ready:
		trip.ready = true
		return
	if path.status != &"ok":
		_finish(unit, path.status)
		return
	if unit.movement_status == &"planning":
		if not _nav.is_walkable(path.goal, RADIUS) or not _nav.is_walkable(unit.position_xz, RADIUS):
			_finish(unit, &"no_path")
			return
		unit.movement_status = &"moving"
		_find_gates(trip)
	var point := unit.position_xz
	if point.distance_to(path.goal) <= 0.001:
		var order := unit.order_queue[0]
		var group := _world.squad(unit.squad_id)
		if order.formation_anchor.is_finite() and group != null and group.id == order.squad_id and group.revision == order.squad_revision:
			unit.facing = group.facing
		_finish(unit, &"arrived")
		return
	if _must_wait(trip, point):
		trip.stalled += 1
		# A slow gate occupant needs more time; default AGI keeps the existing timeout.
		var occupant := _world.character(trip.waiting_for)
		var gate_factor := minf(1.0, occupant.movement_multiplier()) if occupant != null else 1.0
		if trip.stalled > _stall_ticks + ceili((trip.gates.size() + 3.5) / (_step_length * gate_factor)):
			_retry(unit, trip)
		return
	if _follow_anchor(unit, trip):
		return
	if trip.stalled >= 12 and not trip.tried_detour and _detour_tick != _world.tick \
			and unit.order_queue[0].formation_anchor.is_finite() and trip.gates.is_empty() \
			and point.distance_to(path.goal) <= 4.0:
		_detour(unit, trip, path.goal)
	if trip.stalled >= 12 and not trip.tried_detour and _detour_tick != _world.tick \
			and unit.order_queue[0].job_id != 0 and trip.gates.is_empty():
		# A stationary worker at a shared door may block the first leg out.
		# Rejoin the current waypoint, never shortcut intervening terrain.
		var waypoint := path.goal if trip.index >= path.waypoints.size() else path.waypoints[trip.index]
		_detour(unit, trip, waypoint, waypoint == path.goal)
	while not trip.detour.is_empty() and point.distance_to(trip.detour[-1]) < 0.01:
		trip.detour.remove_at(trip.detour.size() - 1)
		trip.stalled = 0
	if not trip.detour.is_empty():
		trip.stalled += 1
		if trip.stalled > _stall_ticks:
			_retry(unit, trip)
		else:
			_move(unit, trip.detour[-1])
		return
	# Skip cell centers only when the swept disc fits along the shortcut.
	var count := path.waypoints.size()
	while trip.index < count:
		var next := path.goal if trip.index + 1 == count else path.waypoints[trip.index + 1]
		if point.distance_squared_to(next) > 16.0 or not _nav.segment_clear(point, next, RADIUS):
			break
		trip.index += 1
		trip.best = INF
		trip.stalled = 0
	var target := path.goal if trip.index == count else path.waypoints[trip.index]
	var distance := point.distance_to(target)
	if distance < trip.best - 0.01:
		trip.best = distance
		trip.stalled = 0
	else:
		trip.stalled += 1
	if trip.stalled > _stall_ticks:
		_retry(unit, trip)
	elif distance > 0.001:
		_move(unit, target)


func step() -> void:
	_march_speed_factors.clear()
	_bins.clear()
	for id in _world.character_ids():
		var unit := _world.character(id)
		unit.previous_xz = unit.position_xz
		if unit.alive and not _active.is_empty():
			var bin := _bucket(unit.position_xz)
			if not _bins.has(bin):
				_bins[bin] = []
			_bins[bin].append(unit)
	var ids := _active.keys()
	ids.sort()
	for i in ids.size():
		var id: int = ids[(_world.tick + i) % ids.size()]
		var unit := _world.character(id)
		if unit == null:
			cancel(id)
			continue
		_advance(unit, _active[id])
