class_name LogisticsSystem
extends RefCounted

signal delivered(job_id: int, destination_id: int, item_id: StringName, amount: int)

const State := preload("res://scripts/core/world_state.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Entry := Inventory.Entry
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Production := preload("res://scripts/production/production_system.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")

var _world: State
var _inventory: Inventory
var _nav: Nav
var _professions: Dictionary
var _output_tick := -1
var _output_sites: Array[State.BuildingState] = []


func _init(world: State, inventory: Inventory, nav: Nav, professions: Dictionary) -> void:
	_professions = professions
	_world = world
	_inventory = inventory
	_nav = nav


func is_store(id: int) -> bool:
	var site: State.BuildingState = _world.buildings.get(id)
	return site != null and site.stage == &"operational" and site.def_id in [&"warehouse", &"granary"] and site.input_targets.is_empty()


func is_well(destination: int) -> bool:
	var site: State.BuildingState = _world.buildings.get(destination)
	return site != null and site.stage == &"operational" and site.def_id == &"well"


func station(destination: int) -> Vector2i:
	if destination != 0 and destination == _world.warehouse_id and _world.inventory(destination) != null:
		return _world.warehouse_access
	var site: State.BuildingState = _world.buildings.get(destination)
	if _local(site) and site.stage in [&"waiting_materials", &"constructing", &"operational"] and _input(site) != null:
		return site.access_cell()
	return Vector2i(-1, -1)


func _local(site: State.BuildingState) -> bool:
	return site != null and site.owner_id == State.PLAYER_ID and (site.def_id == &"field" or not site.entrances.is_empty()) \
		and site.warehouse_id != 0 and site.warehouse_id == _world.warehouse_id


func _input(site: State.BuildingState) -> State.InventoryState:
	var store := _world.inventory(site.input_inventory_id)
	return store if store != null and store.owner_id == site.id else null


func _targets(site: State.BuildingState) -> Dictionary:
	if site.stage in [&"waiting_materials", &"constructing"]:
		var definition: Buildings.Definition = Buildings.DEFINITIONS.get(site.def_id)
		if definition != null:
			return definition.construction_cost
	return site.input_targets if site.stage == &"operational" else {}


func shortage(site: State.BuildingState, item: StringName) -> int:
	if not _local(site):
		return 0
	var store := _input(site)
	if store == null:
		return 0
	var required: int = _targets(site).get(item, 0)
	return maxi(0, required - store.stacks.get(item, 0) - store.reserved_in.get(item, 0))


func needs_collection(site: State.BuildingState) -> bool:
	if site == null or site.stage != &"operational" or not site.recipe_id or site.cycle_id:
		return false
	var recipe: RecipeDef = Production.RECIPES.get(site.recipe_id)
	var output := _output(site)
	if recipe == null or output == null:
		return false
	for item in recipe.outputs:
		if output.stacks.get(item, 0) > 0 and _inventory.space_for(output.id, item) < recipe.outputs[item]:
			return true
	return false


func can_serve(unit: State.CharacterState, destination: int) -> bool:
	if not unit.alive or unit.owner_id != State.PLAYER_ID or destination == 0:
		return false
	if unit.supplies_home():
		var home: State.BuildingState = _world.buildings.get(destination)
		return destination == unit.home_id and _local(home) and home.stage == &"operational" and home.def_id == &"hut"
	if unit.assignment != destination:
		return false
	if not _nav.contains_cell(station(destination)):
		return false
	if unit.profession_id == &"carrier":
		return true
	var site: State.BuildingState = _world.buildings.get(destination)
	if site != null and site.stage == &"operational":
		var role: ProfessionDef = _professions.get(unit.profession_id)
		var recipe: RecipeDef = Production.RECIPES.get(site.recipe_id)
		if role == null or not role.job_tags.has(&"delivery") or recipe == null or not recipe.accepts(role.id):
			return false
		var current: State.JobState = _world.jobs.get(unit.active_job_id)
		if current != null and current.kind == &"delivery" and current.source_id == site.output_inventory_id:
			return true
		if needs_collection(site):
			return _world.inventory(site.output_inventory_id).reserved_out.is_empty()
		return not _world.assigned_workers.get(destination, {}).values().has(&"carrier")
	return unit.profession_id == &"builder" and site != null and site.stage in [&"waiting_materials", &"constructing"]


func free_cargo(unit: State.CharacterState) -> int:
	return maxi(0, unit.cargo_limit() - _inventory.material_load(unit.inventory_id))


# Only explicit local output buffers are collection sources. Build the candidate
# list once per planning tick, never once for every warehouse employee.
func _outputs() -> Array[State.BuildingState]:
	if _output_tick != _world.tick:
		_output_tick = _world.tick
		_output_sites.clear()
		for site in _world.buildings.values():
			if _local(site) and site.stage == &"operational" and site.output_inventory_id != 0:
				_output_sites.append(site)
		for salvage in _world.salvage_sites.values():
			if _local(salvage):
				_output_sites.append(salvage)
	return _output_sites


func _output(site: State.BuildingState) -> State.InventoryState:
	if site.output_inventory_id == site.input_inventory_id:
		return null
	var store := _world.inventory(site.output_inventory_id)
	return store if store != null and store.owner_id == site.id else null


func _receiver(origin: Vector2i, item: StringName, assignment: int, clearing: bool) -> int:
	var depot := is_store(assignment) or assignment == _world.warehouse_id
	var result := _world.buildings[assignment].input_inventory_id if is_store(assignment) else _world.warehouse_id
	var best := INF
	if _inventory.space_for(result, item) > 0:
		var access := station(assignment) if depot else _world.warehouse_access
		best = origin.distance_squared_to(access)
	var fallback := 0
	var fallback_distance := INF
	var own_space := best < INF
	if clearing and depot and own_space:
		return result
	if clearing and not own_space and _inventory.space_for(_world.warehouse_id, item) > 0:
		result = _world.warehouse_id
		best = origin.distance_squared_to(_world.warehouse_access)
	for site in _world.buildings.values():
		if site.stage != &"operational" or not _local(site):
			continue
		var storage := is_store(site.id)
		if storage and depot and not clearing:
			continue
		if not storage and (not site.recipe_id or not site.input_targets.has(item) or shortage(site, item) <= 0):
			continue
		var distance := origin.distance_squared_to(site.access_cell())
		if _inventory.space_for(site.input_inventory_id, item) <= 0:
			continue
		if clearing and not storage:
			if distance < fallback_distance:
				fallback = site.input_inventory_id
				fallback_distance = distance
		elif distance <= best:
			best = distance
			result = site.input_inventory_id
	return fallback if best == INF and fallback else result


func _collection(unit: State.CharacterState, offer: State.JobState, item_filter: StringName) -> void:
	var best := INF
	var best_id := 0
	var clearing_best := false
	var home := _input(_world.buildings[unit.assignment]) if is_store(unit.assignment) else null
	for site in _outputs():
		if unit.assignment != _world.warehouse_id and not is_store(unit.assignment) and site.id != unit.assignment:
			continue
		var clearing := needs_collection(site)
		if not clearing and unit.assignment == _world.warehouse_id and is_well(site.id) and _world.assigned_workers.get(site.id, {}).values().has(&"carrier"):
			continue
		var store := _output(site)
		if store == null:
			continue
		var cell := site.access_cell()
		if site.def_id == &"field":
			for tile in site.cells:
				if unit.position_xz.distance_squared_to(_nav.cell_to_world(tile)) < unit.position_xz.distance_squared_to(_nav.cell_to_world(cell)):
					cell = tile
		var point := _nav.cell_to_world(cell)
		var distance := unit.position_xz.distance_to(point) + point.distance_to(_nav.cell_to_world(_world.warehouse_access))
		if clearing_best and not clearing:
			continue
		if best_id != 0 and clearing_best == clearing and (site.priority < offer.priority or (site.priority == offer.priority \
				and (distance > best or (distance == best and site.id >= best_id)))):
			continue
		for item in store.stacks:
			if item_filter != &"" and item != item_filter:
				continue
			if home != null and not home.allowed_goods.is_empty() and not home.allowed_goods.has(item):
				continue
			if not clearing and home != null and _inventory.space_for(home.id, item) <= 0:
				continue
			var destination := _receiver(cell, item, unit.assignment, clearing)
			if _inventory.get_available(store.id, item) <= 0 or _inventory.space_for(destination, item) <= 0:
				continue
			if _inventory.space_for(unit.inventory_id, item) <= 0:
				continue
			best = distance
			clearing_best = clearing
			best_id = site.id
			offer.source_id = store.id
			offer.pickup_cell = cell
			offer.buffer_id = destination
			offer.priority = site.priority
			offer.item_id = item
			break


func _supply_build(unit: State.CharacterState, offer: State.JobState, item_filter: StringName) -> void:
	var source := _world.warehouse_id if unit.assignment == _world.warehouse_id else _world.buildings[unit.assignment].input_inventory_id
	for site in _world.buildings.values():
		if site.stage not in [&"waiting_materials", &"constructing"] or (offer.supply_site and site.input_inventory_id <= _world.buildings[offer.supply_site].input_inventory_id):
			continue
		for item in _targets(site):
			if item_filter and item != item_filter:
				continue
			var need := shortage(site, item)
			if need <= 0 or _inventory.get_available(source, item) <= 0:
				continue
			offer.supply_site = site.id
			offer.source_id = source
			offer.pickup_cell = offer.station
			offer.buffer_id = site.input_inventory_id
			offer.item_id = item
			offer.amount = need
			break


func offer_for(unit: State.CharacterState, item_filter: StringName = &"") -> State.JobState:
	var target := unit.home_id if unit.supplies_home() else unit.assignment
	if not can_serve(unit, target):
		return null
	var free := free_cargo(unit)
	if free == 0:
		unit.idle_reason = &"insufficient_carry_capacity"
		return null
	var offer := State.JobState.new()
	offer.destination_id = target
	offer.station = station(target)
	var clearing := needs_collection(_world.buildings.get(target))
	if clearing or target == _world.warehouse_id or is_store(target) or is_well(target) or unit.profession_id == &"farmer":
		_collection(unit, offer, item_filter)
		if not offer.source_id and (target == _world.warehouse_id or is_store(target)):
			_supply_build(unit, offer, item_filter)
			if offer.supply_site:
				free = mini(free, offer.amount)
		if offer.source_id == 0:
			unit.idle_reason = &"output_full" if clearing else &"no_eligible_source"
			return null
	else:
		var site := _world.buildings[target]
		offer.source_id = _world.warehouse_id
		offer.pickup_cell = _world.warehouse_access
		offer.buffer_id = site.input_inventory_id
		offer.priority = site.priority
		unit.idle_reason = &"no_demand"
		for item: StringName in _targets(site):
			if not _inventory.is_material(item) or (item_filter != &"" and item_filter != item):
				continue
			var need := shortage(site, item)
			if need <= 0:
				continue
			offer.source_id = _world.warehouse_id
			offer.pickup_cell = _world.warehouse_access
			var nearest := INF
			if _inventory.get_available(offer.source_id, item) > 0:
				nearest = offer.station.distance_squared_to(offer.pickup_cell)
			for storage in _world.buildings.values():
				if storage.stage != &"operational" or not _local(storage) or storage.id == site.id:
					continue
				var source: int = storage.input_inventory_id if is_store(storage.id) else storage.output_inventory_id
				if not source or _inventory.get_available(source, item) <= 0:
					continue
				var pickup: Vector2i = storage.access_cell()
				if storage.def_id == &"field":
					for tile in storage.cells:
						if offer.station.distance_squared_to(tile) < offer.station.distance_squared_to(pickup):
							pickup = tile
				var distance := offer.station.distance_squared_to(pickup)
				if distance < nearest:
					nearest = distance
					offer.source_id = source
					offer.pickup_cell = pickup
			if _inventory.get_available(offer.source_id, item) <= 0:
				unit.idle_reason = &"no_input"
				continue
			if _inventory.space_for(offer.buffer_id, item) <= 0:
				unit.idle_reason = &"output_full"
				continue
			if _inventory.space_for(unit.inventory_id, item) <= 0:
				unit.idle_reason = &"carrier_full"
				continue
			offer.item_id = item
			free = mini(free, need)
			break
		if offer.item_id == &"" and unit.profession_id == &"carrier" and site.stage == &"operational":
			_collection(unit, offer, item_filter)
		if offer.item_id == &"":
			return null
	if offer.buffer_id != _world.warehouse_id:
		var receiver: State.BuildingState = _world.buildings.get(_world.inventory(offer.buffer_id).owner_id)
		if receiver != null and receiver.input_targets.has(offer.item_id):
			free = mini(free, shortage(receiver, offer.item_id))
	offer.amount = mini(free, _inventory.get_available(offer.source_id, offer.item_id))
	offer.amount = mini(offer.amount, _inventory.space_for(offer.buffer_id, offer.item_id))
	offer.amount = mini(offer.amount, _inventory.space_for(unit.inventory_id, offer.item_id))
	return offer if offer.amount > 0 else null


func claim(job: State.JobState, unit: State.CharacterState) -> StringName:
	if not can_serve(unit, job.destination_id):
		return &"invalid_assignment"
	var offer := offer_for(unit, job.item_id)
	if offer == null:
		return unit.idle_reason
	var item := offer.item_id
	var count := offer.amount
	var result := _inventory.reserve_bundle(job.id, [Entry.new(offer.source_id, item, count)],
		[Entry.new(unit.inventory_id, item, count), Entry.new(offer.buffer_id, item, count)])
	if result == &"accepted":
		job.item_id = offer.item_id
		job.supply_site = offer.supply_site
		job.source_id = offer.source_id
		job.pickup_cell = offer.pickup_cell
		job.buffer_id = offer.buffer_id
		job.amount = count
		job.return_attempts = 0
		job.delivery_failure = &""
	return result


func valid_target(job: State.JobState) -> bool:
	if job.station != station(job.destination_id):
		return false
	if job.supply_site:
		var plan: State.BuildingState = _world.buildings.get(job.supply_site)
		return _local(plan) and plan.stage in [&"waiting_materials", &"constructing"] and plan.input_inventory_id == job.buffer_id
	if job.buffer_id != _world.warehouse_id:
		var buffer := _world.inventory(job.buffer_id)
		if buffer == null:
			return false
		var receiver: State.BuildingState = _world.buildings.get(buffer.owner_id)
		if not _local(receiver) or receiver.input_inventory_id != job.buffer_id:
			return false
	if job.loaded or job.source_id == _world.warehouse_id:
		return true
	var source := _world.inventory(job.source_id)
	if source == null:
		return false
	var site: State.BuildingState = _world.buildings.get(source.owner_id, _world.salvage_sites.get(source.owner_id))
	if not _local(site) or site.stage not in [&"operational", &"cancelled"]:
		return false
	var origin := site.input_inventory_id if is_store(site.id) else site.output_inventory_id
	return origin == source.id and (site.access_cell() == job.pickup_cell or (site.def_id == &"field" and site.cells.has(job.pickup_cell)))


func _present(job: State.JobState, unit: State.CharacterState, cell: Vector2i) -> bool:
	return unit.alive and unit.owner_id == job.owner_id and unit.active_job_id == job.id \
		and job.worker_id == unit.id and (unit.position_xz.distance_to(_nav.cell_to_world(cell)) <= 0.001 \
			or (job.access_point.is_finite() and unit.position_xz.is_equal_approx(job.access_point) \
			and unit.position_xz.distance_to(_nav.cell_to_world(cell)) <= 1.0))


func pickup(job: State.JobState, unit: State.CharacterState) -> StringName:
	if job.phase != &"to_source" or job.loaded or not _present(job, unit, job.pickup_cell) or not can_serve(unit, job.destination_id):
		return &"invalid_pickup"
	if _inventory.material_load(unit.inventory_id) > unit.cargo_limit():
		return &"insufficient_carry_capacity"
	var result := _inventory.transfer_reserved(job.source_id, unit.inventory_id, job.item_id, job.amount, job.id, true)
	if result == &"accepted":
		job.loaded = true
		var source := _world.inventory(job.source_id)
		if source.stacks.is_empty() and _world.salvage_sites.has(source.owner_id):
			_world.salvage_sites.erase(source.owner_id)
			_world.recovery_points.erase(source.id)
	return result


func unload(job: State.JobState, unit: State.CharacterState, returning: bool) -> StringName:
	var phase := &"returning" if returning else &"to_destination"
	var cell := _world.warehouse_access if returning or job.buffer_id == _world.warehouse_id else job.station
	if not returning and job.work_cell != Vector2i(-1, -1):
		cell = job.work_cell
	if job.phase != phase or not job.loaded or not _present(job, unit, cell):
		return &"invalid_delivery"
	var target := _world.warehouse_id if returning else job.buffer_id
	var result := _inventory.transfer_reserved(unit.inventory_id, target, job.item_id, job.amount, job.id)
	if result == &"accepted":
		job.loaded = false
	return result
