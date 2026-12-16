class_name GameSession
extends Node

signal world_reset

const State := preload("res://scripts/core/world_state.gd")
const View := preload("res://scripts/presentation/world_view.gd")
const Runner := preload("res://scripts/core/simulation_runner.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Formations := preload("res://scripts/formations/formation_system.gd")
const Production := preload("res://scripts/production/production_system.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Characters := preload("res://scripts/characters/character_system.gd")

@export var world_view: View
@export var female_spawn_indices := PackedInt32Array()
@export var initial_positions: PackedVector2Array
@export var map_bounds := Rect2i(-12, -12, 24, 24)
@export var obstacles: Array[MeshInstance3D] = []
@export var ground: MeshInstance3D
@export var starting_depot := Vector2.INF
@export var starting_planks := 0
@export var depot_capacity := 0
var production: Production
@export_range(1, 1000) var starting_trees := 3
@export_range(1, 1000) var starting_ore_batches := 32
@export_range(1, 1000) var starting_clay_batches := 32
@export_range(1, 1000) var starting_stone_batches := 32
@export var forest_cells := Rect2i()
var buildings: Buildings
var world := State.new()
var inventory := Inventory.new(world)
var formations: Formations
var runner := Runner.new(world)
var navigation: Navigation
var characters: Characters


func _ready() -> void:
	new_game()


func new_game() -> void:
	world = State.new()
	inventory = Inventory.new(world)
	navigation = Navigation.new(map_bounds)
	_register_obstacles()
	runner = Runner.new(world, navigation, inventory)
	var normal := ground.global_basis.y if ground != null else Vector3.UP
	buildings = Buildings.new(world, navigation, inventory, normal)
	runner.buildings = buildings
	runner.jobs.buildings = buildings
	buildings.completed.connect(_open_workplace)
	production = Production.new(world, inventory, Runner.TICKS_PER_SECOND)
	runner.jobs.production = production
	production.cycle_invalidated.connect(runner.jobs.cancel)
	formations = runner.formations
	characters = Characters.new(world, runner, inventory)
	characters.character_died.connect(_on_character_died)
	for i in initial_positions.size():
		world.create_character(initial_positions[i], State.PLAYER_ID, female_spawn_indices.has(i))
	if forest_cells.has_area():
		var cells: Array[Vector2i] = []
		for x in range(forest_cells.position.x, forest_cells.end.x):
			for y in range(forest_cells.position.y, forest_cells.end.y):
				cells.append(Vector2i(x, y))
		if navigation.set_footprint(-1 - obstacles.size(), cells):
			world.forest_id = production.create_source(&"tree", starting_trees)
		else:
			push_error("Forest outside map bounds.")
	if starting_depot.is_finite() and not _initialize_depot(starting_depot, starting_planks):
		push_error("Invalid starting depot.")
	if world_view != null:
		world_view.rebuild(world)
	world_reset.emit()


func _open_workplace(id: int) -> void:
	var site := world.buildings[id]
	match site.def_id:
		&"hut":
			var hut: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
			var limit := hut.beds_for_level(site.level) * hut.provisions_per_bed
			var pantry := world.inventory(site.input_inventory_id)
			pantry.allowed_goods.assign([&"bread", &"water"])
			for item in pantry.allowed_goods:
				pantry.item_limits[item] = limit
				site.input_targets[item] = limit
			pantry.capacity = inventory.goods_capacity(site.input_targets)
		&"warehouse", &"granary":
			world.inventory(site.input_inventory_id).allowed_goods = Buildings.DEFINITIONS[site.def_id].allowed_goods.duplicate()
			var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
			if site.def_id == &"warehouse":
				world.inventory(site.input_inventory_id).allowed_categories.assign([&"material", &"equipment"])
			if site.level == 2:
				inventory.expand_storage(site.input_inventory_id, definition.upgraded_capacity)
			else:
				world.inventory(site.input_inventory_id).capacity = definition.storage_capacity
		&"field":
			production.configure(id, &"harvest_grain")
		&"mill":
			production.configure(id, &"grind_flour")
		&"bakery":
			production.configure(id, &"bake_bread")
		&"mine":
			if not world.deposit_id:
				world.deposit_id = production.create_source(&"ore_deposit", starting_ore_batches)
			production.configure(id, &"mine_ore", world.deposit_id)
		&"charcoal_kiln":
			production.configure(id, &"burn_charcoal")
		&"smelter":
			production.configure(id, &"smelt_iron")
		&"forge":
			production.configure(id, &"forge_spear")
		&"well":
			production.configure(id, &"draw_water")
		&"sawmill":
			production.configure(id, &"saw_planks")
		&"clay_pit":
			if not world.clay_deposit_id:
				world.clay_deposit_id = production.create_source(&"clay_deposit", starting_clay_batches)
			production.configure(id, &"dig_clay", world.clay_deposit_id)
		&"quarry":
			if not world.stone_deposit_id:
				world.stone_deposit_id = production.create_source(&"stone_deposit", starting_stone_batches)
			production.configure(id, &"quarry_stone", world.stone_deposit_id)
		&"brick_kiln":
			production.configure(id, &"fire_bricks")
		&"pottery":
			production.configure(id, &"make_ceramics")
		&"stonecutter":
			production.configure(id, &"cut_stone")
		&"carpenter_shop":
			production.configure(id, &"make_furniture")
		&"bowyer_shop":
			production.configure(id, &"make_bow")
		&"armorer_shop":
			production.configure(id, &"make_shield")
		&"logging_camp":
			# One finite forest for the construction sandbox, shared across camps.
			if not world.forest_id:
				world.forest_id = production.create_source(&"tree", starting_trees)
			production.configure(id, &"fell_tree", world.forest_id)


func enable_building_test() -> bool:
	if world.warehouse_id != 0:
		return true
	return OS.has_feature("editor") and _initialize_depot(Vector2(-5.5, 4.5), 20)


func _initialize_depot(point: Vector2, planks: int) -> bool:
	var cell := navigation.world_to_cell(point)
	var capacity := depot_capacity if depot_capacity > 0 else inventory.material_capacity({&"plank": planks})
	if planks < 0 or depot_capacity < 0 or not navigation.is_walkable(navigation.cell_to_world(cell)) or capacity <= 0:
		return false
	var store := inventory.create_storage(capacity, [&"material", &"equipment"])
	if not store or (planks > 0 and inventory.add_stock(store, &"plank", planks, &"import") != &"accepted"):
		return false
	world.warehouse_access = cell
	world.warehouse_id = store
	return true


func _register_obstacles() -> void:
	# Snapshot static graybox bounds once. Negative keys are reserved for terrain.
	for i in obstacles.size():
		var rock := obstacles[i]
		var bounds := rock.global_transform * rock.get_aabb()
		var low := navigation.world_to_cell(Vector2(bounds.position.x, bounds.position.z))
		var high := Vector2i(Vector2(bounds.end.x, bounds.end.z).ceil()) - map_bounds.position
		var cells: Array[Vector2i] = []
		for x in range(maxi(0, low.x), mini(map_bounds.size.x, high.x)):
			for y in range(maxi(0, low.y), mini(map_bounds.size.y, high.y)):
				cells.append(Vector2i(x, y))
		navigation.set_footprint(-1 - i, cells)


func _physics_process(delta: float) -> void:
	runner.advance(delta)
	if world_view != null:
		world_view.sync_positions(world, runner.interpolation())


func create_character(position_xz: Vector2, owner_id: int = State.PLAYER_ID, female := false, given_name := "") -> int:
	var id := world.create_character(position_xz, owner_id, female, given_name)
	if id != 0 and world_view != null:
		world_view.show_character(id, world.character(id).position_xz, female)
	return id


func _on_character_died(id: int) -> void:
	if world_view != null:
		world_view.remove_character(id)


func remove_character(id: int) -> bool:
	if not world.remove_character(id):
		return false
	runner.cancel_path(id)
	if world_view != null:
		world_view.remove_character(id)
	return true
