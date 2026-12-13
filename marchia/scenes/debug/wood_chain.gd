extends "res://scenes/debug/production_lab.gd"

# Only the two workplaces exist initially. Every material must be earned in simulation.
func _ready() -> void:
	session.world.forest_id = session.production.create_source(&"tree", session.starting_trees)
	var mill := _workplace(&"sawmill", Vector2i(16, 16), &"saw_planks", 0)
	var camp := _workplace(&"logging_camp", Vector2i(12, 5), &"fell_tree", session.world.forest_id)
	if not mill or not camp or session.buildings.commit(&"hut", Vector2i(18, 9), 0) != &"accepted":
		push_error("Cannot initialize wood chain.")
