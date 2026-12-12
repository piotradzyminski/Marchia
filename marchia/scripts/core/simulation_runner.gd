class_name SimulationRunner
extends RefCounted

signal command_processed(sequence: int, result: StringName)

const State := preload("res://scripts/core/world_state.gd")
const Order := preload("res://scripts/core/command.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Movement := preload("res://scripts/navigation/movement_system.gd")
const TICKS_PER_SECOND := 30
const MAX_STEPS := 4

var _world: State
var _navigation: Navigation
var _movement: Movement
var _speed := 1
var _tick_fraction := 0.0
var slowdown_count := 0


func _init(world: State, navigation: Navigation = null) -> void:
	_world = world
	_navigation = navigation
	if navigation != null:
		_movement = Movement.new(world, navigation, TICKS_PER_SECOND)


func cancel_path(id: int) -> void:
	if _movement != null:
		_movement.cancel(id)


func path_for(id: int) -> Navigation.Request:
	return _movement.path_for(id) if _movement != null else null


func interpolation() -> float:
	return 1.0 if _speed == 0 else _tick_fraction


func set_speed(multiplier: int) -> bool:
	if multiplier not in [0, 1, 2, 4]:
		return false
	_speed = multiplier
	if _speed == 0:
		for id in _world.character_ids():
			var unit := _world.character(id)
			unit.previous_xz = unit.position_xz
	return true


func advance(delta: float) -> int:
	if _speed == 0 or delta <= 0.0 or not is_finite(delta):
		return 0
	var ticks := _tick_fraction + delta * TICKS_PER_SECOND * _speed
	if ticks + 1e-9 >= MAX_STEPS + 1:
		# Drop excess real time, never skip a simulation tick.
		slowdown_count += 1
		ticks = MAX_STEPS
	var count := floori(ticks + 1e-9)
	_tick_fraction = maxf(0.0, ticks - count)
	for i in count:
		if _speed == 0:
			return i
		step()
	return count


func submit(command: Order) -> StringName:
	var result := _validate(command)
	if result != &"accepted":
		return result
	var queued := Order.new(command.issuer_id, command.type, command.entity_ids,
		command.target_position, command.queue_mode)
	queued.sequence = _world.next_sequence
	_world.next_sequence += 1
	_world.pending_commands.append(queued)
	return result


func _validate(command: Order) -> StringName:
	if command == null or command.type not in [&"move", &"stop", &"hold"]:
		return &"unsupported_command"
	if command.issuer_id <= 0:
		return &"invalid_issuer"
	if command.queue_mode != &"replace" and (command.type != &"move" or command.queue_mode != &"append"):
		return &"invalid_queue_mode"
	if not command.target_position.is_finite():
		return &"invalid_target"
	if command.entity_ids.is_empty():
		return &"invalid_entity"
	var seen: Dictionary[int, bool] = {}
	for id in command.entity_ids:
		var character := _world.character(id)
		if character == null or seen.has(id):
			return &"invalid_entity"
		if character.owner_id != command.issuer_id:
			return &"not_owned"
		if not character.alive:
			return &"not_alive"
		seen[id] = true
	return &"accepted"


func step() -> void:
	if _speed == 0:
		return
	_world.tick += 1
	var batch := _world.pending_commands
	if not batch.is_empty():
		_world.pending_commands = []
	var results: Array[StringName] = []
	for command in batch:
		# Ownership or membership may have changed since submission.
		var result := _validate(command)
		results.append(result)
		if result == &"accepted":
			var slots: Array[Vector2] = []
			if command.type == &"move" and _movement != null and command.entity_ids.size() > 1:
				slots = _movement.destinations(command.target_position, command.entity_ids.size())
			for id in command.entity_ids:
				var unit := _world.character(id)
				var orders := unit.order_queue
				if command.queue_mode == &"replace":
					cancel_path(id)
					orders.clear()
				if command.type != &"move":
					unit.movement_status = &"holding" if command.type == &"hold" else &"idle"
					unit.previous_xz = unit.position_xz
					continue
				var order := command
				if not slots.is_empty():
					order = Order.new(command.issuer_id, command.type, [id], slots.pop_back(), command.queue_mode)
					order.sequence = command.sequence
				orders.append(order)
				if orders.size() == 1 and _movement != null:
					_movement.begin(unit)
	if _navigation != null:
		_navigation.process_tick()
		_movement.step()
	for i in batch.size():
		command_processed.emit(batch[i].sequence, results[i])
