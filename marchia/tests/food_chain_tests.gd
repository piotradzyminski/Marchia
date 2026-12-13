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
	for tick in 12000:
		s.runner.step()
		if tick % 6:
			continue
		var water := _cargo(s, 4, &"water")
		if water > 0:
			water_trip = true
			if s.inventory.ledger_balance(&"water") != depot.stacks.get(&"water", 0) + water:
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
		if depot.stacks.get(&"bread", 0) == 24 and depot.stacks.get(&"water", 0) == 10:
			break
	if not water_trip or not self_supply or not carrier_trip or depot.stacks.get(&"water", 0) != 10 \
			or depot.stacks.get(&"bread", 0) != 24 or not Storage._balanced(s):
		return "Delivery failure %s / %s / %s / %s / %s" % [water_trip, self_supply, carrier_trip, depot.stacks, w.stock_ledger]
	if w.stock_ledger[&"grain"][&"recipe"] > -12 or w.stock_ledger[&"flour"][&"recipe"] != -12:
		return "Missing recipe inputs."
	return ""
