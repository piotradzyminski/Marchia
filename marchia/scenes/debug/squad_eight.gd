extends Node

const Session := preload("res://scripts/core/game_session.gd")

@onready var session: Session = $GameSession


func _ready() -> void:
	session.world_reset.connect(_setup)
	_setup()


func _setup() -> void:
	var ids := PackedInt64Array(session.world.character_ids())
	for i in ids.size():
		var id := ids[i]
		var item := &"shield" if i < 4 else &"long_spear"
		var slot := &"off_hand" if i < 4 else &"main_hand"
		var stock: Dictionary[StringName, int] = {}
		stock[item] = 1
		var inventory := session.inventory
		if inventory.initialize_backpack(id, 6, stock) != &"accepted" or inventory.equip(
				id, session.world.character(id).inventory_id, item, slot) != &"accepted":
			push_error("Cannot initialize squad equipment.")
			return
	var squad := session.formations.create_squad(1, ids)
	$HUD/Selection.select_squad(squad)
