extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Storage := preload("res://tests/storage_tests.gd")


static func _cargo(s: Session, id: int, item: StringName) -> int:
	var pack := s.world.inventory(s.world.character(id).inventory_id)
	return pack.stacks.get(item, 0) if pack else 0


static func build_well(scene: Node) -> String:
	var s := preload("res://tests/job_tests.gd")._setup(scene)
	var w := s.world
	var runner := s.runner
	if runner.submit_plan(&"well", Vector2i(9, 4), 0) != &"accepted":
		return "Cannot plan a well."
	runner.step()
	var site: Session.State.BuildingState = w.buildings.values()[0]
	runner.submit_assignment(1, &"builder", site.id)
	for tick in 1800:
		runner.step()
		if site.stage == &"operational":
			break
	if s.production.recipe_for(site.id) == null or site.recipe_id != &"draw_water":
		return "Well did not open after construction."
	runner.submit_stock_target(site.id, 2)
	runner.submit_assignment(2, &"carrier", site.id)
	for tick in 900:
		runner.step()
		if _cargo(s, 2, &"water") > 0:
			break
	if _cargo(s, 2, &"water") != 2 or s.inventory.get_available(w.warehouse_id, &"water") != 0:
		return "Water was not physically collected."
	runner.submit_assignment(2, &"")
	for tick in 600:
		runner.step()
	if s.inventory.get_available(w.warehouse_id, &"water") != 2 or not Storage._balanced(s) or not w.reservations.is_empty():
		return "Unassigning the water carrier lost or duplicated cargo."
	return ""


static func food_chain(scene: Node) -> String:
	return await _run(scene, false)


static func mill_carrier(scene: Node) -> String:
	return await _run(scene, true)


static func busy_doors(scene: Node) -> String:
	return await _run(scene, false, 17)


static func distant_bakery(scene: Node) -> String:
	return await _run(scene, false, 19)


static func _run(scene: Node, supply_mill: bool, bakery_x := 0) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/food_chain.tscn") != OK:
		return "Cannot load food chain."
	await tree.scene_changed
	var plans := tree.current_scene.get_node("HUD/Plans")
	if not plans.visible or plans.active:
		return "Cannot inspect food buildings."
	var s: Session = tree.current_scene.get_node("GameSession")
	s.set_physics_process(false)
	if bakery_x:
		s.new_game()
		tree.current_scene.setup_chain(Vector2i(7, 17), Vector2i(bakery_x, 10))
	var w := s.world
	var depot := w.inventory(w.warehouse_id)
	if depot == null or w.buildings.size() != 4 or not w.stock_ledger.is_empty():
		return "Invalid food chain setup."
	var sites: Dictionary[StringName, Session.State.BuildingState] = {}
	for site in w.buildings.values():
		sites[site.def_id] = site
	if s.runner.submit_assignment(1, &"farmer", sites[&"well"].id) == &"accepted":
		return "Well accepted a farmer."
	if supply_mill:
		s.runner.submit_assignment(6, &"carrier", sites[&"mill"].id)
	var water_trip := false
	var self_supply := false
	var carrier_trip := false
	var material := &"grain" if supply_mill else &"flour"
	var workshop := sites[&"bakery" if supply_mill else &"mill"]
	for tick in 42000:
		s.runner.step()
		if tick % 6:
			continue
		var water := _cargo(s, 4, &"water")
		if water > 0:
			water_trip = true
			if not Storage._balanced(s):
				return "Water duplicated during pickup."
		if _cargo(s, 3 if supply_mill else 2, &"flour" if supply_mill else &"grain") > 0:
			self_supply = true
			if workshop.cycle_id:
				return "Worker produced during self-supply."
		carrier_trip = carrier_trip or _cargo(s, 6, material) > 0
		if _cargo(s, 2 if supply_mill else 3, material) > 0:
			return "Worker bypassed assigned carrier."
		if tick % 120 == 0 and not Storage._balanced(s):
			return "Unbalanced inventory at tick %d" % tick
		if depot.stacks.get(&"bread", 0) == 24 and depot.stacks.get(&"water", 0) in [10, 11]:
			break
	if not water_trip or not self_supply or not carrier_trip or depot.stacks.get(&"water", 0) not in [10, 11] \
			or depot.stacks.get(&"bread", 0) != 24 or not Storage._balanced(s):
		return "Delivery failure %s / %s / %s / %s / %s" % [water_trip, self_supply, carrier_trip, depot.stacks, w.stock_ledger]
	if w.stock_ledger[&"grain"][&"recipe"] > -48 or w.stock_ledger[&"flour"][&"recipe"] != -48 or w.stock_ledger[&"water"][&"recipe"] != -24:
		return "Missing recipe inputs."
	return ""


static func _open(s: Session, kind: StringName, x: int) -> Session.State.BuildingState:
	if s.buildings.commit(kind, Vector2i(x, 4), 0) != &"accepted":
		return null
	var site := s.world.buildings[s.world.buildings.keys().back()]
	site.stage = &"operational"
	s.buildings.completed.emit(site.id)
	return site


static func nearby_suppliers(scene: Node) -> String:
	var jobs := preload("res://tests/job_tests.gd")
	var s: Session = jobs._setup(scene)
	var field := _open(s, &"field", 7)
	var mill := _open(s, &"mill", 10)
	var bakery := _open(s, &"bakery", 13)
	var well := _open(s, &"well", 16)
	var inv := s.inventory
	var depot := s.world.warehouse_id
	inv.consume(depot, &"plank", 10, &"export")
	inv.add_stock(depot, &"water", 2, &"import")
	inv.add_stock(well.output_inventory_id, &"water", 2, &"import")
	inv.add_stock(field.output_inventory_id, &"grain", 4, &"import")
	if inv.space_for(mill.input_inventory_id, &"grain") != 12 or inv.space_for(mill.output_inventory_id, &"flour") != 12:
		return "Mill buffers must fit three batches."
	if inv.space_for(bakery.input_inventory_id, &"flour") != 6 or inv.space_for(bakery.input_inventory_id, &"water") != 3 or inv.space_for(bakery.output_inventory_id, &"bread") != 3:
		return "Bakery buffers must respect individual ingredient limits."
	s.runner.submit_assignment(1, &"farmer", field.id)
	s.runner.submit_assignment(2, &"carrier", bakery.id)
	jobs._advance(s, 6)
	if s.world.inventory(well.output_inventory_id).reserved_out.get(&"water") != 2:
		return "Well did not win the initial reservation."
	jobs._advance(s, 560)
	if inv.get_available(mill.input_inventory_id, &"grain") != 4 or inv.ledger_balance(&"grain") != 4:
		return "Farmer failed to deliver the harvest directly."
	jobs._advance(s, 450)
	if inv.get_available(bakery.input_inventory_id, &"water") != 3 or inv.get_available(depot, &"water") != 1 or inv.get_available(well.output_inventory_id, &"water") != 0:
		return "Water delivery %s %s %s %s" % [s.world.inventory(bakery.input_inventory_id).stacks, s.world.inventory(depot).stacks, s.world.inventory(well.output_inventory_id).stacks, s.world.character(2).idle_reason]
	return ""


static func granary(scene: Node) -> String:
	var jobs := preload("res://tests/job_tests.gd")
	var s: Session = jobs._setup(scene)
	var granary := _open(s, &"granary", 7)
	var field := _open(s, &"field", 12)
	var store := granary.input_inventory_id
	for item: StringName in [&"wood", &"plank", &"water"]:
		if s.inventory.add_stock(store, item, 1, &"import") == &"accepted":
			return "Granary accepted non-food."
	for item: StringName in [&"grain", &"flour", &"bread"]:
		if s.inventory.space_for(store, item) <= 0:
			return "Granary refused food."
	s.inventory.add_stock(field.output_inventory_id, &"grain", 4, &"import")
	s.runner.submit_assignment(1, &"carrier", granary.id)
	jobs._advance(s, 900)
	if s.inventory.get_available(store, &"grain") != 4 or not Storage._balanced(s):
		return "Granary failed to receive grain."
	var mill := _open(s, &"mill", 4)
	s.runner.submit_assignment(2, &"miller", mill.id)
	jobs._advance(s, 1100)
	if s.inventory.get_available(store, &"grain") or s.inventory.ledger_balance(&"flour") != 4 or not Storage._balanced(s):
		return "Miller failed to supply from granary."
	return ""
