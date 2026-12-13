class_name BuildingSystem
extends RefCounted

const State := preload("res://scripts/core/world_state.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Movement := preload("res://scripts/navigation/movement_system.gd")
const Definition := preload("res://scripts/content/building_def.gd")
const DEFINITIONS := {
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
	for building in _world.buildings.values():
		for door in building.entrances:
			if plan.cells.has(door):
				return &"invalid_entrance"
			goals.append(door)
	if not _nav.connected_after_block(_world.warehouse_access, goals, plan.cells):
		return &"disconnected"
	return &"accepted"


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
