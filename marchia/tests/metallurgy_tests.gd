extends RefCounted

const Food := preload("res://tests/food_chain_tests.gd")
const Jobs := preload("res://tests/job_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")


static func metallurgy(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.depot_capacity = 100
	s.starting_trees = 8
	s.starting_ore_batches = 2
	s.initial_positions.append_array(PackedVector2Array([Vector2(3.5, 8.5), Vector2(6.5, 8.5),
		Vector2(9.5, 8.5), Vector2(12.5, 8.5)]))
	s.new_game()
	var w := s.world
	var roles := [&"miner", &"craftsman", &"craftsman", &"blacksmith", &"woodcutter"]
	var kinds := [&"mine", &"charcoal_kiln", &"smelter", &"forge", &"logging_camp"]
	for i in kinds.size():
		var site := Food._open(s, kinds[i], 4 + 3 * i)
		if site == null or not site.output_inventory_id:
			return "Cannot configure %s." % kinds[i]
		s.runner.submit_assignment(i + 1, roles[i], site.id)
	s.runner.submit_assignment(6, &"carrier", w.warehouse_id)
	for tick in 12000:
		s.runner.step()
		if s.inventory.get_available(w.warehouse_id, &"spear") == 4:
			break
	if s.inventory.get_available(w.warehouse_id, &"spear") != 4 or not Storage._balanced(s):
		return "Incomplete chain: %s" % w.inventory(w.warehouse_id).stacks
	if w.resource_nodes[w.deposit_id].remaining or s.inventory.ledger_balance(&"ore") or s.inventory.ledger_balance(&"iron"):
		return "Incorrect consumption of finite resources."
	return ""


static func shared_deposit(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.starting_ore_batches = 1
	var a := Food._open(s, &"mine", 7)
	var b := Food._open(s, &"mine", 10)
	if not a or not b or a.resource_id != b.resource_id:
		return "Missing shared deposit."
	if s.production.configure(a.id, &"mine_ore", s.production.create_source(&"tree", 1)):
		return "Mine accepted a tree."
	s.runner.submit_assignment(1, &"miner", a.id)
	s.runner.submit_assignment(2, &"miner", b.id)
	for tick in 1800:
		s.runner.step()
	if s.inventory.ledger_balance(&"ore") != 2 or not Storage._balanced(s):
		return "Two miners could not share the last batch safely."
	return ""


static func forge_pickup(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var forge := Food._open(s, &"forge", 7)
	var warehouse := Food._open(s, &"warehouse", 12)
	var granary := Food._open(s, &"granary", 16)
	if not forge or not warehouse or not granary:
		return "Cannot open collection sites."
	var inv := s.inventory
	if inv.space_for(granary.input_inventory_id, &"spear") != 0:
		return "Granary accepts equipment."
	if inv.add_stock(forge.output_inventory_id, &"spear", 3, &"import") != &"accepted":
		return "Cannot fill forge."
	s.runner.submit_assignment(1, &"carrier", warehouse.id)
	var loaded := false
	for tick in 1800:
		s.runner.step()
		if Food._cargo(s, 1, &"spear") > 0:
			loaded = true
		if inv.get_available(warehouse.input_inventory_id, &"spear") == 3:
			break
	if not loaded or inv.get_available(warehouse.input_inventory_id, &"spear") != 3 or not Storage._balanced(s):
		return "Physical collection from forge failed."
	return ""
