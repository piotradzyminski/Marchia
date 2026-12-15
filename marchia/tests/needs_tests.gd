extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Food := preload("res://tests/food_chain_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const State := preload("res://scripts/core/world_state.gd")


static func last_loaf(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var granary := Food._open(s, &"granary", 10)
	var store := granary.input_inventory_id
	s.inventory.add_stock(store, &"bread", 1, &"import")
	w.character(1).food_minutes = 0
	w.character(2).food_minutes = 0
	for tick in 6:
		s.runner.step()
	var task: State.JobState = w.jobs.get(w.character(1).active_job_id)
	if task == null or task.kind != &"meal" or w.character(2).need_issue != &"no_bread":
		return "Two residents could claim the same loaf."
	if s.inventory.get_available(store, &"bread") or w.inventory(store).stacks.get(&"bread") != 1:
		return "Food removed before arrival."
	s.runner.jobs.interrupt(w.character(1), &"direct_order")
	if not w.reservations.is_empty() or s.inventory.get_available(store, &"bread") != 1:
		return "Interrupted meal retained a reservation."
	for tick in 900:
		s.runner.step()
	if w.character(1).food_minutes <= 0 or w.character(2).food_minutes or s.inventory.ledger_balance(&"bread") != 0 or not Storage._balanced(s):
		return "Last loaf was lost or duplicated."
	return ""


static func break_and_resume(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var home := Food._open(s, &"hut", 7)
	var field := Food._open(s, &"field", 13)
	var granary := Food._open(s, &"granary", 10)
	s.inventory.add_stock(granary.input_inventory_id, &"bread", 1, &"import")
	var worker := s.world.character(1)
	s.runner.submit_assignment(1, &"farmer", field.id)
	for tick in 90:
		s.runner.step()
	if not worker.active_job_id or worker.home_id != home.id:
		return "Missing assignment or home."
	worker.food_minutes = 0
	worker.awake_left = 0
	var rested := false
	var meal := false
	var before := 0
	for tick in 5000:
		s.runner.step()
		var task: State.JobState = s.world.jobs.get(worker.active_job_id)
		if task and task.kind == &"meal":
			meal = true
		if task and task.kind == &"rest" and task.phase == &"working":
			if not worker.food_minutes:
				return "Rest took precedence over food."
			rested = true
			before = s.inventory.ledger_balance(&"grain")
		if rested and worker.awake_left and s.inventory.ledger_balance(&"grain") > before:
			break
	if not meal or not rested or not worker.awake_left or worker.assignment != field.id or s.inventory.ledger_balance(&"grain") <= before:
		return "Farmer failed to resume after meal and rest."
	if not Storage._balanced(s) or s.inventory.ledger_balance(&"bread"):
		return "Consumption was not recorded."
	return ""


static func personal_food(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var worker := s.world.character(1)
	s.inventory.initialize_backpack(1, 5, {&"bread": 1})
	worker.food_minutes = 1
	s.runner.set_speed(0)
	for tick in 60:
		s.runner.step()
	if worker.food_minutes != 1:
		return "Hunger advanced during pause."
	s.runner.set_speed(4)
	for tick in 30:
		s.runner.step()
	if worker.food_minutes != State.RESIDENT.meal_minutes or worker.active_job_id or s.inventory.ledger_balance(&"bread"):
		return "Personal food was not eaten first."
	return ""


static func shortage(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var worker := s.world.character(1)
	worker.food_minutes = 0
	var field := Food._open(s, &"field", 7)
	s.runner.submit_assignment(1, &"farmer", field.id)
	for tick in 1800:
		s.runner.step()
	if not worker.alive or worker.need_issue != &"no_bread" or worker.food_minutes or not s.inventory.ledger_balance(&"grain"):
		return "Hunger blocked food production or restored satiety."
	var granary := Food._open(s, &"granary", 12)
	s.inventory.add_stock(granary.input_inventory_id, &"bread", 1, &"import")
	for tick in 2400:
		s.runner.step()
		if worker.food_minutes:
			break
	if not worker.food_minutes or worker.need_issue or not Storage._balanced(s):
		return "No retry after restocking."
	return ""


static func housing(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var home := Food._open(s, &"hut", 7)
	for i in 3:
		s.world.create_character(Vector2(3.5 + i, 9.5))
	for tick in 30:
		s.runner.step()
	var housed := 0
	for id in s.world.character_ids():
		if s.world.character(id).home_id == home.id:
			housed += 1
	if housed != 4:
		return "Hut capacity ignored."
	s.world.character(1).awake_left = 0
	for tick in 6:
		s.runner.step()
	s.runner.submit_upgrade(home.id)
	for tick in 30:
		s.runner.step()
	if s.world.character(1).home_id or s.world.character(1).active_job_id:
		return "Rest continued during upgrade."
	return ""


static func needs_demo(scene: Node) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/needs.tscn") != OK:
		return "Cannot load needs demo."
	await tree.scene_changed
	var s: GameSession = tree.current_scene.get_node("GameSession")
	s.set_physics_process(false)
	var worker := s.world.character(1)
	for tick in 5000:
		s.runner.step()
		if worker.awake_left > 3 and worker.food_minutes > 2 and worker.active_job_id:
			if s.world.jobs[worker.active_job_id].kind == &"produce" and Storage._balanced(s):
				return ""
	return "Demo farmer did not resume work."


static func home_supply(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.female_spawn_indices = PackedInt32Array([1])
	s.depot_capacity = 100
	s.new_game()
	var w := s.world
	var hut := Food._open(s, &"hut", 9)
	var pantry := hut.input_inventory_id
	var carrier := w.character(2)
	for item: StringName in [&"bread", &"water"]:
		s.inventory.add_stock(w.warehouse_id, item, 10, &"import")
	var loaded := false
	for tick in 6500:
		s.runner.step()
		if Food._cargo(s, 2, &"bread") or Food._cargo(s, 2, &"water"):
			loaded = true
		if s.inventory.get_available(pantry, &"bread") == 8 and s.inventory.get_available(pantry, &"water") == 8:
			break
	if not loaded or not carrier.is_female or carrier.home_id != hut.id or carrier.assignment or carrier.profession_id or not carrier.supplies_home():
		return "Missing household carrier."
	for item: StringName in [&"bread", &"water"]:
		if s.inventory.get_available(pantry, item) != 8 or s.inventory.get_available(w.warehouse_id, item) != 2:
			return "Wrong household stock: %s" % w.inventory(pantry).stacks
	if s.inventory.space_for(pantry, &"plank") or not Storage._balanced(s):
		return "Invalid pantry or ledger."
	s.runner.submit_assignment(2, &"farmer")
	for tick in 60:
		s.runner.step()
	if carrier.profession_id != &"farmer" or carrier.assignment:
		return "Household duty overrode player assignment."
	return ""


static func private_meals(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var hut := Food._open(s, &"hut", 14)
	var pantry := hut.input_inventory_id
	var granary := Food._open(s, &"granary", 5)
	for i in 3:
		w.create_character(Vector2(4.5 + i, 9.5))
	var outsider := w.character(w.character_ids().back())
	s.inventory.add_stock(pantry, &"bread", 2, &"import")
	s.inventory.add_stock(granary.input_inventory_id, &"bread", 1, &"import")
	for tick in 30:
		s.runner.step()
	w.character(1).food_minutes = 0
	outsider.food_minutes = 0
	for tick in 6:
		s.runner.step()
	if w.inventory(pantry).reserved_out.get(&"bread") != 1 or w.inventory(granary.input_inventory_id).reserved_out.get(&"bread") != 1:
		return "Home priority or private access failed."
	for tick in 1200:
		s.runner.step()
	if not w.character(1).food_minutes or not outsider.food_minutes or not Storage._balanced(s):
		return "Meals failed."
	outsider.food_minutes = 0
	for tick in 600:
		s.runner.step()
	if outsider.food_minutes or s.inventory.get_available(pantry, &"bread") != 1:
		return "Outsider consumed private food."
	return ""
