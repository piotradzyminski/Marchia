class_name WorldView
extends Node3D

const State := preload("res://scripts/core/world_state.gd")
const SampleSprite := preload("res://scenes/debug/sample_sprite.gd")

@onready var units: Node3D = $Units
var _views: Dictionary[int, Node3D] = {}


func unit_view(id: int) -> Node3D:
	return _views.get(id)


func show_character(id: int, position_xz: Vector2, female := false) -> void:
	var view := unit_view(id)
	if not is_instance_valid(view):
		view = Node3D.new()
		var sprite := SampleSprite.new()
		sprite.setup(Color("bb6592") if female else Color("249eaa"))
		view.add_child(sprite)
		units.add_child(view)
		_views[id] = view
	view.position = Vector3(position_xz.x, 0.0, position_xz.y)


func remove_character(id: int) -> void:
	var view := unit_view(id)
	_views.erase(id)
	if is_instance_valid(view):
		view.free()


func sync_positions(state: State, alpha: float) -> void:
	for id in _views:
		var unit := state.character(id)
		var point := unit.previous_xz.lerp(unit.position_xz, alpha)
		_views[id].position = Vector3(point.x, 0.0, point.y)


func rebuild(state: State) -> void:
	for id: int in _views.keys():
		remove_character(id)
	for id in state.character_ids():
		var unit := state.character(id)
		if unit.alive:
			show_character(id, unit.position_xz, unit.is_female)
