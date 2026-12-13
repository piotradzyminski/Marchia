class_name WorldState
extends RefCounted

const Order := preload("res://scripts/core/command.gd")
const PLAYER_ID := 1

class SquadState:
	var id: int
	var owner_id: int
	var leader_id: int
	var member_ids := PackedInt64Array()
	var formation_id: StringName
	var front_ids := PackedInt64Array()
	var stationary_ticks := 0
	var speed_factor := 1.0
	var anchor_xz := Vector2.ZERO
	var facing := Vector2.ZERO
	var slot_assignments: Dictionary[int, Vector2] = {}
	var cohesion := 0.0
	var formed := false
	var formation_state: StringName = &"forming"
	var march_sequence := 0
	var march_goal := Vector2.ZERO
	var revision := 0


class InventoryState:
	var id: int
	var owner_id: int
	var capacity: int
	var stacks: Dictionary[StringName, int] = {}


class CharacterState:
	var id: int
	var position_xz: Vector2
	var previous_xz: Vector2
	var facing := Vector2.DOWN
	var movement_status: StringName = &"idle"
	var owner_id: int
	var alive := true
	var inventory_id := 0
	var squad_id := 0
	var equipment: Dictionary[StringName, StringName] = {}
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
var _inventories: Dictionary[int, InventoryState] = {}
var _squads: Dictionary[int, SquadState] = {}


func _allocate_id() -> int:
	if _next_id == 9223372036854775807:
		return 0
	var id := _next_id
	_next_id += 1
	return id


func attach_backpack(character_id: int, capacity: int) -> InventoryState:
	var unit := character(character_id)
	if unit == null or not unit.alive or unit.inventory_id != 0 or capacity <= 0:
		return null
	var pack := InventoryState.new()
	pack.id = _allocate_id()
	if pack.id == 0:
		return null
	pack.owner_id = character_id
	pack.capacity = capacity
	_inventories[pack.id] = pack
	unit.inventory_id = pack.id
	return pack


func inventory(id: int) -> InventoryState:
	return _inventories.get(id)


func squad(id: int) -> SquadState:
	return _squads.get(id)


func squad_ids() -> Array[int]:
	return _squads.keys()


func _register_squad(owner_id: int) -> SquadState:
	var group := SquadState.new()
	group.id = _allocate_id()
	if group.id == 0:
		return null
	group.owner_id = owner_id
	_squads[group.id] = group
	return group


func _detach_member(id: int) -> void:
	var unit := character(id)
	var group := squad(unit.squad_id)
	if group == null:
		return
	group.member_ids.remove_at(group.member_ids.find(id))
	group.slot_assignments.erase(id)
	group.front_ids.clear()
	group.stationary_ticks = 0
	group.march_sequence = 0
	unit.squad_id = 0
	group.revision += 1
	if group.member_ids.is_empty():
		_squads.erase(group.id)
	elif group.leader_id == id:
		group.leader_id = group.member_ids[0]


func create_character(position_xz: Vector2, owner_id: int = PLAYER_ID) -> int:
	if owner_id <= 0 or not position_xz.is_finite():
		return 0
	var id := _allocate_id()
	if id == 0:
		return 0
	_characters[id] = CharacterState.new(id, position_xz, owner_id)
	return id


func remove_character(id: int) -> bool:
	var unit := character(id)
	if unit == null or not unit.equipment.is_empty():
		return false
	# Until recovery is implemented, removal must never discard physical stock.
	if unit.inventory_id != 0:
		if not inventory(unit.inventory_id).stacks.is_empty():
			return false
		_inventories.erase(unit.inventory_id)
	_detach_member(id)
	return _characters.erase(id)


func character(id: int) -> CharacterState:
	return _characters.get(id)


func character_ids() -> Array[int]:
	return _characters.keys()
