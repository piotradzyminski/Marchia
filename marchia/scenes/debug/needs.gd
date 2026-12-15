extends "res://scenes/debug/production_lab.gd"


func _ready() -> void:
	var field := _workplace(&"field", Vector2i(5, 8), &"harvest_grain", 0)
	if not field or session.buildings.commit(&"hut", Vector2i(12, 6), 0) != &"accepted":
		push_error("Cannot initialize the needs demo.")
		return
	var world := session.world
	var hut := world.buildings[world.buildings.keys().back()]
	hut.stage = &"operational"
	session.buildings.completed.emit(hut.id)
	if session.inventory.add_stock(world.warehouse_id, &"bread", 1, &"import") != &"accepted":
		push_error("Missing bread for the needs demo.")
		return
	var farmer := world.character(1)
	farmer.food_minutes = 2
	farmer.awake_left = 3
	session.runner.submit_assignment(1, &"farmer", field)
	session.runner.set_speed(4)
