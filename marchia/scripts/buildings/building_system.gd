class_name BuildingSystem
extends RefCounted

signal completed(site_id: int)

const State := preload("res://scripts/core/world_state.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Movement := preload("res://scripts/navigation/movement_system.gd")
const Definition := preload("res://scripts/content/building_def.gd")
const DEFINITIONS := {
	&"sawmill": preload("res://resources/buildings/sawmill.tres"),
	&"field": preload("res://resources/buildings/field.tres"),
	&"mill": preload("res://resources/buildings/mill.tres"),
	&"bakery": preload("res://resources/buildings/bakery.tres"),
	&"well": preload("res://resources/buildings/well.tres"),
	&"logging_camp": preload("res://resources/buildings/logging_camp.tres"),
	&"hut": preload("res://resources/buildings/hut.tres"),
	&"warehouse": preload("res://resources/buildings/warehouse.tres"),
}


class Preview:
	var result: StringName = &"invalid_plan"
	var cells: Array[Vector2i] = []
	var entrances: Array[Vector2i] = []
	var capacity := 0


var _world: State
var _nav: Navigation
var _inventory: Inventory
var _flat: bool


func _init(world: State, nav: Navigation, inventory: Inventory, ground_normal: Vector3) -> void:
	_world = world
	_nav = nav
	_inventory = inventory
	# Current graybox terrain is a single plane.
	_flat = ground_normal.normalized().is_equal_approx(Vector3.UP)


func _rotate(offset: Vector2i, turns: int) -> Vector2i:
	for i in turns:
		offset = Vector2i(-offset.y, offset.x)
	return offset


func preview(kind: StringName, cell: Vector2i, turns: int) -> Preview:
	var plan := Preview.new()
	var definition: Definition = DEFINITIONS.get(kind)
	if definition == null or not definition.is_valid() or definition.id != kind or turns < 0 or turns > 3:
		return plan
	plan.capacity = _inventory.material_capacity(definition.construction_cost)
	if plan.capacity == 0:
		return plan
	for offset in definition.footprint_cells:
		plan.cells.append(cell + _rotate(offset, turns))
	for offset in definition.entrances:
		plan.entrances.append(cell + _rotate(offset, turns))
	plan.result = _validate(plan)
	return plan


func _validate(plan: Preview) -> StringName:
	if not _flat:
		return &"slope"
	if _world.inventory(_world.warehouse_id) == null:
		return &"no_warehouse"
	for cell in plan.cells:
		if not _nav.contains_cell(cell):
			return &"outside_map"
		if cell == _world.warehouse_access or not _nav.is_walkable(_nav.cell_to_world(cell)):
			return &"occupied"
	# Check the full disc, including a unit standing just across a cell edge.
	for id in _world.character_ids():
		var unit := _world.character(id)
		if not unit.alive:
			continue
		for cell in plan.cells:
			var corner := _nav.cell_to_world(cell) - Vector2.ONE * 0.5
			var nearest := unit.position_xz.clamp(corner, corner + Vector2.ONE)
			if unit.position_xz.distance_squared_to(nearest) < Movement.RADIUS * Movement.RADIUS:
				return &"character_present"
	var goals: Array[Vector2i] = plan.entrances.duplicate()
	for door in plan.entrances:
		if not _nav.contains_cell(door) or not _nav.is_walkable(_nav.cell_to_world(door)):
			return &"invalid_entrance"
	for salvage in _world.salvage_sites.values():
		if plan.cells.has(salvage.entrances[0]):
			return &"invalid_entrance"
		goals.append(salvage.entrances[0])
	for building in _world.buildings.values():
		for door in building.entrances:
			if plan.cells.has(door):
				return &"invalid_entrance"
			goals.append(door)
	if not _nav.connected_after_block(_world.warehouse_access, goals, plan.cells):
		return &"disconnected"
	return &"accepted"


func begin_work(site: State.BuildingState) -> bool:
	if site.stage == &"constructing":
		return _world.reservations.has(site.id)
	if site.stage != &"waiting_materials":
		return false
	var definition: Definition = DEFINITIONS[site.def_id]
	var lines: Array[Inventory.Entry] = []
	for item in definition.construction_cost:
		var amount := definition.construction_cost[item]
		if _inventory.get_available(site.input_inventory_id, item) < amount:
			return false
		lines.append(Inventory.Entry.new(site.input_inventory_id, item, amount))
	if _inventory.reserve_bundle(site.id, lines, []) != &"accepted":
		return false
	site.stage = &"constructing"
	return true


func advance_work(id: int, ticks: int) -> bool:
	var site: State.BuildingState = _world.buildings.get(id)
	if site == null or site.stage != &"constructing" or ticks <= 0:
		return false
	var definition: Definition = DEFINITIONS[site.def_id]
	if site.work_done + ticks < definition.work_ticks:
		site.work_done += ticks
		return true
	if not _inventory.finish_construction(id, site.input_inventory_id, definition.construction_cost):
		return false
	site.work_done = definition.work_ticks
	site.stage = &"operational"
	completed.emit(id)
	return true


func can_cancel(id: int) -> bool:
	var site: State.BuildingState = _world.buildings.get(id)
	return site != null and site.owner_id == State.PLAYER_ID and site.stage in [&"waiting_materials", &"constructing"]


func cancel_plan(id: int) -> void:
	if not can_cancel(id):
		return
	var site := _world.buildings[id]
	if _world.reservations.has(id):
		_inventory.release_reservations(id)
	_nav.set_footprint(id, site.cells, false)
	site.stage = &"cancelled"
	_world.buildings.erase(id)
	# Keep the original inventory at the entrance. Collection still requires a physical trip.
	if not _world.inventory(site.input_inventory_id).stacks.is_empty():
		site.output_inventory_id = site.input_inventory_id
		site.input_inventory_id = 0
		_world.salvage_sites[id] = site
		_world.recovery_points[site.output_inventory_id] = _nav.cell_to_world(site.entrances[0])


func commit(kind: StringName, cell: Vector2i, turns: int) -> StringName:
	var plan := preview(kind, cell, turns)
	if plan.result != &"accepted":
		return plan.result
	var building := State.BuildingState.new()
	building.id = _world._allocate_id()
	if building.id == 0:
		return &"id_exhausted"
	building.owner_id = State.PLAYER_ID
	building.warehouse_id = _world.warehouse_id
	building.def_id = kind
	building.cell = cell
	building.rotation = turns
	building.cells = plan.cells
	building.entrances = plan.entrances
	building.input_inventory_id = _inventory.create_storage(plan.capacity, [&"material"], building.id)
	if building.input_inventory_id == 0:
		return &"id_exhausted"
	# Bounds and ID are validated before the single-threaded commit.
	_nav.set_footprint(building.id, building.cells)
	_world.buildings[building.id] = building
	return &"accepted"
