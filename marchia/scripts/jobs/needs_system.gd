extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Nav := preload("res://scripts/navigation/navigation_service.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Resident := State.RESIDENT
const RETRY_MINUTES := 10

var _world: State
var _inventory: Inventory
var _nav: Nav
var _minute: int


func _init(world: State, inventory: Inventory, nav: Nav, minute: int) -> void:
	_world = world
	_inventory = inventory
	_nav = nav
	_minute = minute


func update() -> void:
	if _world.tick % _minute:
		return
	var vacancies: Dictionary[int, int] = {}
	for site in _world.buildings.values():
		if site.def_id == &"hut" and site.owner_id == State.PLAYER_ID and site.stage == &"operational":
			vacancies[site.id] = Buildings.DEFINITIONS[site.def_id].beds
	var homeless: Array[State.CharacterState] = []
	for id in _world.character_ids():
		var unit := _world.character(id)
		if not unit.alive or unit.owner_id != State.PLAYER_ID:
			continue
		unit.food_minutes = maxi(0, unit.food_minutes - 1)
		unit.thirst_minutes = maxi(0, unit.thirst_minutes - 1)
		unit.awake_left = maxi(0, unit.awake_left - 1)
		if vacancies.get(unit.home_id, 0) > 0:
			vacancies[unit.home_id] -= 1
		else:
			unit.home_id = 0
			homeless.append(unit)
	for unit in homeless:
		while not vacancies.is_empty():
			var home: int = vacancies.keys().front()
			if vacancies[home] <= 0:
				vacancies.erase(home)
				continue
			unit.home_id = home
			vacancies[home] -= 1
			break


# The existing meal job is a physical consumption trip. item_id distinguishes food
# from drink without adding a parallel reservation or movement lifecycle.
func _consume(unit: State.CharacterState, item: StringName) -> bool:
	if item not in [&"bread", &"water"] or _inventory.consume(unit.inventory_id, item, 1, &"consumption") != &"accepted":
		return false
	if item == &"water":
		unit.thirst_minutes = Resident.drink_minutes
		unit.drink_issue = &""
		unit.failed_drink_store = 0
		unit.drink_retry = 0
	else:
		unit.food_minutes = Resident.meal_minutes
		unit.need_issue = &""
		unit.failed_store = 0
	return true


func _provision_issue(unit: State.CharacterState, item: StringName, issue: StringName) -> void:
	if item == &"water":
		unit.drink_issue = issue
	else:
		unit.need_issue = issue


func _provision(unit: State.CharacterState, item: StringName) -> State.JobState:
	var job := State.JobState.new()
	var best := INF
	var stores: Dictionary[int, Vector2i] = {}
	var home: State.BuildingState = _world.buildings.get(unit.home_id)
	var private_store := 0
	var failed := unit.failed_drink_store if item == &"water" else unit.failed_store
	if home != null and home.def_id == &"hut" and home.owner_id == unit.owner_id and home.stage == &"operational":
		private_store = home.input_inventory_id
		stores[private_store] = home.access_cell()
	if _world.warehouse_id:
		stores[_world.warehouse_id] = _world.warehouse_access
	for site in _world.buildings.values():
		if site.owner_id != unit.owner_id or site.stage != &"operational":
			continue
		if site.def_id in [&"warehouse", &"granary"]:
			stores[site.input_inventory_id] = site.access_cell()
		elif item == &"water" and site.def_id == &"well" and site.output_inventory_id:
			# Only already-produced water can be collected from a well.
			stores[site.output_inventory_id] = site.access_cell()
	for store in stores:
		if _inventory.get_available(store, item) <= 0:
			continue
		var distance := unit.position_xz.distance_squared_to(_nav.cell_to_world(stores[store]))
		if store == private_store and store != failed:
			distance = -1.0
		if store == failed:
			distance += 1e12
		if distance < best:
			best = distance
			job.source_id = store
			job.station = stores[store]
	if not job.source_id:
		_provision_issue(unit, item, &"no_water" if item == &"water" else &"no_bread")
		return null
	if not unit.inventory_id:
		_inventory.initialize_backpack(unit.id, Resident.backpack_capacity, {})
	job.id = _world._allocate_id()
	var outgoing := Inventory.Entry.new(job.source_id, item, 1)
	var incoming := Inventory.Entry.new(unit.inventory_id, item, 1)
	if not job.id or _inventory.reserve_bundle(job.id, [outgoing], [incoming]) != &"accepted":
		_provision_issue(unit, item, &"pack_full")
		return null
	job.kind = &"meal"
	job.item_id = item
	job.destination_id = job.source_id if job.source_id == _world.warehouse_id else _world.inventory(job.source_id).owner_id
	job.duration_ticks = 1
	_provision_issue(unit, item, &"")
	return job


func plan(unit: State.CharacterState) -> State.JobState:
	if unit.squad_id:
		return null
	var can_food := _world.tick >= unit.need_retry
	if can_food and not unit.food_minutes:
		if _inventory.get_available(unit.inventory_id, &"bread") > 0 and _consume(unit, &"bread"):
			return null
		var meal := _provision(unit, &"bread")
		if meal != null:
			return meal
		unit.need_retry = _world.tick + RETRY_MINUTES * _minute
	if not unit.thirst_minutes and _world.tick >= unit.drink_retry:
		if _inventory.get_available(unit.inventory_id, &"water") > 0 and _consume(unit, &"water"):
			return null
		var drink := _provision(unit, &"water")
		if drink != null:
			return drink
		unit.drink_retry = _world.tick + RETRY_MINUTES * _minute
	if can_food and not unit.awake_left and unit.home_id:
		var home: State.BuildingState = _world.buildings.get(unit.home_id)
		if home != null and home.stage == &"operational":
			var rest := State.JobState.new()
			rest.id = _world._allocate_id()
			if not rest.id:
				return null
			rest.kind = &"rest"
			rest.station = home.access_cell()
			rest.destination_id = home.id
			rest.duration_ticks = Resident.rest_minutes * _minute
			return rest
	return null


func finish(job: State.JobState, unit: State.CharacterState) -> bool:
	if job.kind == &"rest":
		unit.awake_left = Resident.awake_minutes
		if unit.need_issue == &"no_route":
			unit.need_issue = &""
		return true
	var item := job.item_id if job.item_id else &"bread"
	if item not in [&"bread", &"water"]:
		return false
	if job.source_id != _world.warehouse_id:
		var source: State.BuildingState = _world.buildings.get(job.destination_id)
		if source == null or source.owner_id != unit.owner_id or source.stage != &"operational":
			return false
		if source.def_id == &"hut" and unit.home_id != source.id:
			return false
		if job.source_id != source.input_inventory_id and not (item == &"water" and source.def_id == &"well" and job.source_id == source.output_inventory_id):
			return false
	if _inventory.transfer_reserved(job.source_id, unit.inventory_id, item, 1, job.id) != &"accepted":
		return false
	return _consume(unit, item)


func interrupted(job: State.JobState, unit: State.CharacterState, blocked: bool) -> void:
	if blocked:
		if job.kind == &"meal" and job.item_id == &"water":
			unit.failed_drink_store = job.source_id
			unit.drink_issue = &"no_route"
			unit.drink_retry = _world.tick + RETRY_MINUTES * _minute
		else:
			unit.failed_store = job.source_id
			unit.need_issue = &"no_route"
			unit.need_retry = _world.tick + RETRY_MINUTES * _minute


static func effort(unit: State.CharacterState, ticks: int) -> int:
	if unit.food_minutes:
		return ticks
	var scaled := ticks * Resident.hungry_efficiency + unit.effort_remainder
	unit.effort_remainder = scaled % 100
	@warning_ignore("integer_division")
	return scaled / 100
