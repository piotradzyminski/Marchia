class_name MovementSystem
extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const RADIUS := 0.3
const SPEED := 2.4
const BUCKET := 2.0
const MAX_RETRIES := 2

class Travel:
	var path: Nav.Request
	var index := 0
	var best := INF
	var stalled := 0
	var retries := 0
	var ready := false
	var gates: Array[Vector2i] = []
	var reserved := false


var _world: State
var _nav: Nav
var _active: Dictionary[int, Travel] = {}
var _bins: Dictionary[Vector2i, Array] = {}
var _reservations: Dictionary[Vector2i, int] = {}
var _step_length: float
var _stall_ticks: int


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
	trip.path = _nav.request_path(unit.id, unit.position_xz, goal, 1)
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
	if point.distance_to(_nav.cell_to_world(trip.gates.front())) > 2.4:
		return false
	for cell in trip.gates:
		if _reservations.has(cell):
			return true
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


func _can_step(start: Vector2, end: Vector2, nearby: Array[State.CharacterState]) -> bool:
	if not _nav.segment_clear(start, end, RADIUS):
		return false
	for other in nearby:
		var point := other.position_xz
		var closest := Geometry2D.get_closest_point_to_segment(point, start, end)
		if closest.distance_squared_to(point) < 4.0 * RADIUS * RADIUS:
			return false
	return true


func _move(unit: State.CharacterState, target: Vector2) -> void:
	var start := unit.position_xz
	var nearby := _neighbors(unit)
	var desired := start.move_toward(target, _step_length) - start
	# Both agents prefer their own right when approaching head-on.
	for angle: float in [0.0, 0.65, 1.2, 1.65, -0.65, -1.2, -1.65]:
		var delta := desired.rotated(angle)
		var end := start + delta
		if _can_step(start, end, nearby):
			unit.position_xz = end
			unit.facing = delta.normalized()
			return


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
		_finish(unit, &"arrived")
		return
	if _must_wait(trip, point):
		trip.stalled += 1
		if trip.stalled > _stall_ticks:
			_retry(unit, trip)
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
