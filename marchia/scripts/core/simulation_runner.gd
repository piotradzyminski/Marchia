class_name SimulationRunner
extends RefCounted

signal command_processed(sequence: int, result: StringName)

const State := preload("res://scripts/core/world_state.gd")
const Order := preload("res://scripts/core/command.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Movement := preload("res://scripts/navigation/movement_system.gd")
const Formations := preload("res://scripts/formations/formation_system.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Jobs := preload("res://scripts/jobs/job_system.gd")
const TICKS_PER_SECOND := 30
const MAX_STEPS := 4

var formations: Formations
var buildings: Buildings
var jobs: Jobs
var _world: State
var _navigation: Navigation
var _movement: Movement
var _speed := 1
var _tick_fraction := 0.0
var slowdown_count := 0


func _init(world: State, navigation: Navigation = null, inventory: Inventory = null) -> void:
	_world = world
	_navigation = navigation
	if navigation != null:
		_movement = Movement.new(world, navigation, TICKS_PER_SECOND)
		var stock := inventory if inventory != null else Inventory.new(world)
		formations = Formations.new(world, navigation, stock)
		jobs = Jobs.new(world, navigation, _movement, stock, TICKS_PER_SECOND)


func cancel_path(id: int) -> void:
	if _movement != null:
		_movement.cancel(id)


func path_for(id: int) -> Navigation.Request:
	return _movement.path_for(id) if _movement != null else null


func interpolation() -> float:
	return 1.0 if _speed == 0 else _tick_fraction


func speed() -> int:
	return _speed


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


func submit_squad(issuer_id: int, squad_id: int, kind: StringName,
		target: Vector2 = Vector2.ZERO, mode: StringName = &"replace") -> StringName:
	var squad := _world.squad(squad_id)
	if squad == null:
		return &"invalid_squad"
	var command := Order.new(issuer_id, kind, squad.member_ids, target, mode)
	command.squad_id = squad.id
	command.squad_revision = squad.revision
	return submit(command)


func submit_assignment(id: int, profession: StringName, destination: int = 0, request_check := false) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"assign_job", [id], Vector2.ZERO)
	command.profession_id = profession
	command.assignment = destination
	command.request_check = request_check
	return submit(command)


func submit_recipe(id: int, recipe_id: StringName) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"set_recipe", [], Vector2.ZERO)
	command.assignment = id
	command.selected_recipe_id = recipe_id
	return submit(command)

func submit_storage_policy(id: int, item: StringName, mode: StringName, target: int = 0) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"set_storage_policy", [], Vector2.ZERO)
	command.assignment = id
	command.policy_item_id = item
	command.policy_mode = mode
	command.policy_target = target
	return submit(command)


func submit_stock_target(id: int, target: int) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"set_stock_target", [], Vector2.ZERO)
	command.assignment = id
	command.stock_target = target
	return submit(command)


func submit_production(id: int, paused: bool, priority: int) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"set_production", [], Vector2.ZERO)
	command.assignment = id
	command.production_paused = paused
	command.site_priority = priority
	return submit(command)


func submit_upgrade(id: int) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"upgrade", [], Vector2.ZERO)
	command.assignment = id
	return submit(command)


func submit_cancel_building(id: int) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"cancel_building", [], Vector2.ZERO)
	command.assignment = id
	return submit(command)


func submit_plan(kind: StringName, cell: Vector2i, turns: int) -> StringName:
	var command := Order.new(State.PLAYER_ID, &"plan", [], Vector2.ZERO)
	command.building_def_id = kind
	command.cell = cell
	command.turns = turns
	return submit(command)


func submit(command: Order) -> StringName:
	var result := _validate(command)
	if result != &"accepted":
		return result
	var queued := Order.new(command.issuer_id, command.type, command.entity_ids,
		command.target_position, command.queue_mode)
	queued.sequence = _world.next_sequence
	queued.squad_id = command.squad_id
	queued.squad_revision = command.squad_revision
	queued.formation_id = command.formation_id
	queued.front = command.front
	queued.building_def_id = command.building_def_id
	queued.selected_recipe_id = command.selected_recipe_id
	queued.cell = command.cell
	queued.turns = command.turns
	queued.profession_id = command.profession_id
	queued.assignment = command.assignment
	queued.production_paused = command.production_paused
	queued.site_priority = command.site_priority
	queued.stock_target = command.stock_target
	queued.policy_item_id = command.policy_item_id
	queued.policy_mode = command.policy_mode
	queued.policy_target = command.policy_target
	queued.request_check = command.request_check
	_world.next_sequence += 1
	_world.pending_commands.append(queued)
	return result


func _validate(command: Order) -> StringName:
	if command != null and command.type == &"set_storage_policy":
		if jobs == null or command.issuer_id != State.PLAYER_ID or not command.entity_ids.is_empty():
			return &"invalid_command"
		return jobs._inventory.validate_policy(command.assignment, command.policy_item_id,
			command.policy_mode, command.policy_target)
	if command != null and command.type == &"set_recipe":
		if jobs == null or jobs.production == null or command.issuer_id != State.PLAYER_ID or not command.entity_ids.is_empty():
			return &"invalid_command"
		return &"accepted" if jobs.production.can_request_recipe(command.assignment, command.selected_recipe_id) else &"invalid_target"
	if command != null and command.type in [&"set_production", &"set_stock_target"]:
		if jobs == null or jobs.production == null or command.issuer_id != State.PLAYER_ID or not command.entity_ids.is_empty() \
				or command.site_priority < -1 or command.site_priority > 2 or command.stock_target < 0:
			return &"invalid_command"
		return &"accepted" if jobs.production.recipe_for(command.assignment) != null else &"invalid_target"
	if command != null and command.type in [&"cancel_building", &"upgrade"]:
		if buildings == null or jobs == null or command.issuer_id != State.PLAYER_ID or not command.entity_ids.is_empty():
			return &"invalid_target"
		if command.type == &"upgrade":
			return &"accepted" if buildings.can_upgrade(command.assignment) else &"invalid_target"
		return &"accepted" if buildings.can_cancel(command.assignment) else &"invalid_target"
	if command != null and command.type == &"plan" and buildings != null:
		if command.issuer_id != State.PLAYER_ID or not command.entity_ids.is_empty() or command.queue_mode != &"replace":
			return &"invalid_plan"
		return buildings.preview(command.building_def_id, command.cell, command.turns).result
	if command == null or command.type not in [&"move", &"stop", &"hold", &"create_squad", &"form", &"assign_job"]:
		return &"unsupported_command"
	if command.type == &"assign_job":
		if jobs == null or command.squad_id != 0 or command.issuer_id != State.PLAYER_ID:
			return &"invalid_assignment"
		if command.request_check and (not OS.has_feature("editor") or command.assignment == 0):
			return &"invalid_assignment"
		if command.profession_id in [&"farmer", &"miller"] and command.assignment:
			var staff: Dictionary = _world.assigned_workers.get(command.assignment, {}).duplicate()
			for pending in _world.pending_commands:
				if pending.type == &"assign_job":
					for id in pending.entity_ids:
						staff.erase(id)
						if pending.assignment == command.assignment:
							staff[id] = pending.profession_id
			for id in command.entity_ids:
				staff[id] = command.profession_id
			var field: State.BuildingState = _world.buildings.get(command.assignment)
			if field != null:
				var definition: Buildings.Definition = Buildings.DEFINITIONS[field.def_id]
				var slots := definition.farmer_slots
				if command.profession_id == &"miller":
					slots = definition.upgraded_miller_slots if field.level == 2 else definition.miller_slots
				if slots and staff.values().count(command.profession_id) > slots:
					return &"occupied"
		var check := jobs.validate_assignment(command.profession_id, command.assignment)
		if check != &"accepted":
			return check
	if command.type in [&"create_squad", &"form"] and formations == null:
		return &"unsupported_command"
	if command.type == &"form" and command.squad_id == 0:
		return &"invalid_squad"
	if command.issuer_id <= 0:
		return &"invalid_issuer"
	if command.squad_id != 0:
		var squad := _world.squad(command.squad_id)
		if squad == null:
			return &"invalid_squad"
		if squad.owner_id != command.issuer_id:
			return &"not_owned"
		if squad.revision != command.squad_revision or squad.member_ids != command.entity_ids:
			return &"squad_changed"
		if command.type == &"form":
			var layout := formations.preview(squad.id, command.formation_id, command.target_position, command.front)
			if layout == null:
				return &"invalid_formation"
			if layout.missing > 0:
				return &"missing_equipment"
			if not layout.blocked.is_empty():
				return &"blocked"
		if command.type == &"move" and squad.formation_id != &"" and formations != null:
			var check := formations.validate_goal(squad, command.target_position)
			if check != &"accepted":
				return check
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
		if command.type == &"assign_job" and not character.allows_role(command.profession_id):
			return &"invalid_profession"
		if not character.alive:
			return &"not_alive"
		if command.type == &"create_squad" and character.squad_id != 0:
			return &"already_assigned"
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
		if command.type == &"plan":
			results.append(buildings.commit(command.building_def_id, command.cell, command.turns))
			continue
		# Ownership or membership may have changed since submission.
		var result := _validate(command)
		if command.type == &"set_recipe":
			if result == &"accepted":
				result = &"accepted" if jobs.production.request_recipe(command.assignment, command.selected_recipe_id) else &"invalid_target"
			results.append(result)
			continue
		if command.type == &"set_storage_policy":
			if result == &"accepted":
				result = jobs._inventory.set_policy(command.assignment, command.policy_item_id,
					command.policy_mode, command.policy_target)
			results.append(result)
			continue
		if command.type == &"set_stock_target":
			if result == &"accepted":
				var site: State.BuildingState = _world.buildings[command.assignment]
				site.stock_target = command.stock_target
				site.recipe_stock_targets[site.recipe_id] = command.stock_target
			results.append(result)
			continue
		if command.type == &"set_production":
			if result == &"accepted":
				jobs.configure_production(_world.buildings[command.assignment], command.production_paused, command.site_priority)
			results.append(result)
			continue
		if command.type == &"upgrade":
			if result == &"accepted":
				if buildings.start_upgrade(command.assignment):
					jobs.close_site(command.assignment, true)
				else:
					result = &"invalid_target"
			results.append(result)
			continue
		if command.type == &"cancel_building":
			if result == &"accepted":
				jobs.close_site(command.assignment)
				buildings.cancel_plan(command.assignment)
			results.append(result)
			continue
		if result == &"accepted" and command.type == &"assign_job":
			if command.request_check and not jobs.request_check(command.profession_id, command.assignment, command.entity_ids[0]):
				results.append(&"occupied")
				continue
			for id in command.entity_ids:
				jobs.assign(_world.character(id), command.profession_id, command.assignment, command.request_check)
			results.append(result)
			continue
		if result == &"accepted" and command.type == &"create_squad":
			var created := formations.create_squad(command.issuer_id, command.entity_ids)
			results.append(&"accepted" if created != 0 else &"invalid_squad")
			continue
		if result == &"accepted" and command.type == &"form":
			result = formations.assign_slots(command.issuer_id, command.squad_id,
				command.formation_id, command.target_position, command.front)
			if result == &"accepted":
				command.type = &"move"
		results.append(result)
		if result == &"accepted":
			var slots: Array[Vector2] = []
			var squad := _world.squad(command.squad_id)
			var march := command.type == &"move" and squad != null and squad.formation_id != &"" and formations != null
			if not march and command.type == &"move" and _movement != null and command.entity_ids.size() > 1:
				slots = _movement.destinations(command.target_position, command.entity_ids.size())
			for id in command.entity_ids:
				var unit := _world.character(id)
				if jobs != null:
					jobs.interrupt(unit, &"direct_order")
					unit.resume_work_tick = _world.tick + Jobs.PLAN_INTERVAL
				var orders := unit.order_queue
				if command.queue_mode == &"replace":
					cancel_path(id)
					orders.clear()
				if command.type != &"move":
					unit.movement_status = &"holding" if command.type == &"hold" else &"idle"
					unit.previous_xz = unit.position_xz
					continue
				var order := command
				if march or not slots.is_empty():
					var goal: Vector2
					if march:
						goal = command.target_position + (squad.slot_assignments[id] - squad.anchor_xz)
					else:
						goal = slots.pop_back()
					order = Order.new(command.issuer_id, command.type, [id], goal, command.queue_mode)
					if march:
						order.formation_anchor = command.target_position
					order.sequence = command.sequence
					order.squad_id = command.squad_id
					order.squad_revision = command.squad_revision
				orders.append(order)
				if orders.size() == 1 and _movement != null:
					_movement.begin(unit)
	if _navigation != null:
		jobs.needs.update()
		jobs.plan()
		_navigation.process_tick()
		_movement.step()
		formations.step()
		jobs.work()
	for i in batch.size():
		command_processed.emit(batch[i].sequence, results[i])
