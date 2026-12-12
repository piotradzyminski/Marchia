class_name WorldState
extends RefCounted

const Order := preload("res://scripts/core/command.gd")
const PLAYER_ID := 1

class CharacterState:
	var id: int
	var position_xz: Vector2
	var previous_xz: Vector2
	var facing := Vector2.DOWN
	var movement_status: StringName = &"idle"
	var owner_id: int
	var alive := true
	var order_queue: Array[Order] = []

	func _init(entity_id: int, position: Vector2, owner: int) -> void:
		id = entity_id
		position_xz = position
		previous_xz = position
		owner_id = owner


var tick := 0
var next_sequence := 1
var pending_commands: Array[Order] = []
var _next_id: int = 1
var _characters: Dictionary[int, CharacterState] = {}


func create_character(position_xz: Vector2, owner_id: int = PLAYER_ID) -> int:
	if owner_id <= 0 or not position_xz.is_finite() or _next_id == 9223372036854775807:
		return 0
	var id := _next_id
	_next_id += 1
	_characters[id] = CharacterState.new(id, position_xz, owner_id)
	return id


func remove_character(id: int) -> bool:
	return _characters.erase(id)


func character(id: int) -> CharacterState:
	return _characters.get(id)


func character_ids() -> Array[int]:
	return _characters.keys()
