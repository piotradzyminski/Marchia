class_name GameSession
extends Node

signal world_reset

const State := preload("res://scripts/core/world_state.gd")
const View := preload("res://scripts/presentation/world_view.gd")
const Runner := preload("res://scripts/core/simulation_runner.gd")
const Navigation := preload("res://scripts/navigation/navigation_service.gd")
const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Formations := preload("res://scripts/formations/formation_system.gd")

@export var world_view: View
@export var initial_positions: PackedVector2Array
@export var map_bounds := Rect2i(-12, -12, 24, 24)
@export var obstacles: Array[MeshInstance3D] = []
var world := State.new()
var inventory := Inventory.new(world)
var formations: Formations
var runner := Runner.new(world)
var navigation: Navigation


func _ready() -> void:
	new_game()


func new_game() -> void:
	world = State.new()
	inventory = Inventory.new(world)
	navigation = Navigation.new(map_bounds)
	_register_obstacles()
	runner = Runner.new(world, navigation, inventory)
	formations = runner.formations
	for point in initial_positions:
		world.create_character(point)
	if world_view != null:
		world_view.rebuild(world)
	world_reset.emit()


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


func create_character(position_xz: Vector2, owner_id: int = State.PLAYER_ID) -> int:
	var id := world.create_character(position_xz, owner_id)
	if id != 0 and world_view != null:
		world_view.show_character(id, world.character(id).position_xz)
	return id


func remove_character(id: int) -> bool:
	if not world.remove_character(id):
		return false
	runner.cancel_path(id)
	if world_view != null:
		world_view.remove_character(id)
	return true
