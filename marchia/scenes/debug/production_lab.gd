extends Node

const Session := preload("res://scripts/core/game_session.gd")
@onready var session: Session = $GameSession


# Two pre-existing workplaces, separate from the playable construction scenario.
func _ready() -> void:
	var depot := session.world.warehouse_id
	var source := session.production.create_source(&"tree", 6)
	var mill := _workplace(&"sawmill", Vector2i(16, 16), &"saw_planks", 0)
	var camp := _workplace(&"logging_camp", Vector2i(12, 5), &"fell_tree", source)
	if not mill or not camp or session.inventory.consume(depot, &"plank", 20, &"export") != &"accepted" \
			or session.inventory.add_stock(depot, &"wood", 6, &"import") != &"accepted":
		push_error("Invalid production scenario")
		return
	session.runner.submit_assignment(1, &"craftsman", mill)
	session.runner.submit_assignment(2, &"woodcutter", camp)


func _workplace(kind: StringName, cell: Vector2i, recipe: StringName, source: int) -> int:
	if session.buildings.commit(kind, cell, 0) != &"accepted":
		return 0
	var site := session.world.buildings[session.world.buildings.keys().back()]
	site.stage = &"operational"
	return site.id if session.production.configure(site.id, recipe, source) else 0
