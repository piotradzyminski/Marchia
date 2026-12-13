extends "res://scenes/debug/production_lab.gd"


func _ready() -> void:
	setup_chain(Vector2i(12, 16), Vector2i(17, 10))


func setup_chain(well_cell: Vector2i, bakery_cell: Vector2i) -> void:
	var field := _workplace(&"field", Vector2i(5, 8), &"harvest_grain", 0)
	var mill := _workplace(&"mill", Vector2i(12, 6), &"grind_flour", 0)
	var bakery := _workplace(&"bakery", bakery_cell, &"bake_bread", 0)
	var well := _workplace(&"well", well_cell, &"draw_water", 0)
	if not field or not mill or not bakery or not well:
		push_error("Cannot initialize field %d, mill %d, bakery %d, well %d." % [field, mill, bakery, well])
		return
	var runner := session.runner
	runner.submit_stock_target(well, 10)
	runner.submit_stock_target(bakery, 24)
	runner.submit_stock_target(field, 8)
	runner.submit_stock_target(mill, 8)
	runner.submit_assignment(1, &"farmer", field)
	runner.submit_assignment(2, &"miller", mill)
	runner.submit_assignment(3, &"baker", bakery)
	runner.submit_assignment(4, &"carrier", well)
	runner.submit_assignment(5, &"carrier", session.world.warehouse_id)
	runner.submit_assignment(6, &"carrier", bakery)
	runner.submit_assignment(7, &"carrier", session.world.warehouse_id)
