extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Session := Jobs.Session
const State := Session.State
const Order := Jobs.Order


static func _factory(s: Session, kind: StringName, x: int, source := 0) -> State.BuildingState:
	if s.buildings.commit(kind, Vector2i(x, 4), 0) != &"accepted":
		return null
	var site := s.world.buildings[s.world.buildings.keys().back()]
	site.stage = &"operational"
	var recipe := &"saw_planks" if kind == &"sawmill" else &"fell_tree"
	return site if s.production.configure(site.id, recipe, source) else null


static func _wood(s: Session) -> void:
	s.inventory.consume(s.world.warehouse_id, &"plank", 10, &"export")
	s.inventory.add_stock(s.world.warehouse_id, &"wood", 6, &"import")


static func stock_target(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := _factory(s, &"sawmill", 9)
	var depot := s.world.warehouse_id
	s.inventory.consume(depot, &"plank", 10, &"export")
	s.inventory.add_stock(site.input_inventory_id, &"wood", 4, &"import")
	if s.runner.submit_stock_target(site.id, -1) == &"accepted" or s.runner.submit_stock_target(depot, 1) == &"accepted":
		return "Invalid stock target accepted."
	s.runner.submit_stock_target(site.id, 10)
	s.runner.submit_assignment(1, &"craftsman", site.id)
	s.runner.submit_assignment(2, &"carrier", depot)
	Jobs._advance(s, 90)
	if site.cycle_id or s.world.character(1).idle_reason != &"target_reached":
		return "Full warehouse target did not prevent production."
	s.inventory.consume(depot, &"plank", 1, &"export")
	var started := false
	var collected := false
	for i in 1200:
		s.runner.step()
		started = started or site.cycle_id != 0
		collected = collected or s.world.inventory(depot).reserved_in.has(&"plank")
		if started and s.production.projected_stock(&"plank") != 13:
			return "Wrong projected stock during production or transport."
	if not collected or s.inventory.get_available(depot, &"plank") != 13 or not Storage._balanced(s):
		return "Consumption did not trigger exactly one full batch and collection."
	return ""


static func shared_target(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var a := _factory(s, &"sawmill", 7)
	var b := _factory(s, &"sawmill", 14)
	s.inventory.consume(s.world.warehouse_id, &"plank", 10, &"export")
	for site in [a, b]:
		s.inventory.add_stock(site.input_inventory_id, &"wood", 4, &"import")
		s.runner.submit_stock_target(site.id, 14)
	s.runner.submit_assignment(1, &"craftsman", a.id)
	s.runner.submit_assignment(2, &"craftsman", b.id)
	Jobs._advance(s, 900)
	if s.production.projected_stock(&"plank") != 14 or not s.world.reservations.is_empty():
		return "Two mills launched redundant cycles."
	return ""


static func eco_t08(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := _factory(s, &"sawmill", 9)
	_wood(s)
	var w := s.world
	var unit := w.character(1)
	s.runner.submit_assignment(1, &"craftsman", site.id)
	var loaded := false
	for i in 500:
		s.runner.step()
		var job: State.JobState = w.jobs.get(unit.active_job_id)
		if job != null and job.kind == &"delivery" and job.loaded:
			loaded = true
			if site.cycle_id or job.progress or w.inventory(unit.inventory_id).stacks.get(&"wood") != 2:
				return "Work during self-supply."
		if site.cycle_id and w.jobs[site.cycle_id].phase == &"working":
			break
	if not loaded or not site.cycle_id:
		return "Missing physical self-supply."
	var cycle := w.jobs[site.cycle_id]
	var input := w.inventory(site.input_inventory_id)
	var output := w.inventory(site.output_inventory_id)
	if cycle.progress or cycle.duration_ticks != 300 or input.reserved_out.get(&"wood") != 2 or output.reserved_in_capacity != 4:
		return "Cycle did not lock full input and output."
	Jobs._advance(s, 299)
	if not output.stacks.is_empty() or input.stacks.get(&"wood") != 2:
		return "Partial commit before final tick."
	s.runner.step()
	if not input.stacks.is_empty() or output.stacks.get(&"plank") != 4 or cycle.phase != &"complete" \
			or site.cycle_id or not w.reservations.is_empty() or s.production.finish(cycle, unit) or not Storage._balanced(s):
		return "Incorrect or repeatable production commit."
	return ""


static func eco_t09(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := _factory(s, &"sawmill", 9)
	_wood(s)
	s.runner.submit_assignment(1, &"craftsman", site.id)
	s.runner.submit_assignment(2, &"carrier", site.id)
	s.runner.submit(Order.new(1, &"hold", [2], Vector2.ZERO))
	Jobs._advance(s, 90)
	if not s.world.jobs.is_empty() or s.inventory.get_available(s.world.warehouse_id, &"wood") != 6:
		return "Temporary absence incorrectly triggered self-supply."
	s.runner.submit(Order.new(1, &"stop", [2], Vector2.ZERO))
	Jobs._advance(s, 900)
	if s.inventory.get_available(site.output_inventory_id, &"plank") != 4 or s.world.character(1).inventory_id:
		return "Carrier and craftsman did not separate duties."
	return ""


static func eco_t10(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := _factory(s, &"sawmill", 9)
	var w := s.world
	s.inventory.consume(w.warehouse_id, &"plank", 8, &"export")
	s.inventory.add_stock(site.input_inventory_id, &"wood", 4, &"import")
	s.inventory.add_stock(site.output_inventory_id, &"plank", 1, &"import")
	s.runner.submit_assignment(1, &"craftsman", site.id)
	Jobs._advance(s, 450)
	if not w.jobs.is_empty() or not w.reservations.is_empty() or w.character(1).idle_reason != &"output_full":
		return "Insufficient output space did not block the full batch."
	s.runner.submit_assignment(2, &"carrier", w.warehouse_id)
	Jobs._advance(s, 2000)
	if s.inventory.get_available(w.warehouse_id, &"plank") != 20 or s.inventory.get_available(site.output_inventory_id, &"plank") != 1 \
			or not w.inventory(site.input_inventory_id).stacks.is_empty() or not Storage._balanced(s):
		return "Collection failed to unblock two cycles."
	return ""


static func production_interruption(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := _factory(s, &"sawmill", 9)
	var w := s.world
	s.inventory.add_stock(site.input_inventory_id, &"wood", 2, &"import")
	for id in w.character_ids():
		s.runner.submit_assignment(id, &"craftsman", site.id)
	Jobs._advance(s, 60)
	if not site.cycle_id or w.reservations.size() != 1 or w.jobs[site.cycle_id].progress:
		return "Remote or duplicate work."
	Jobs._advance(s, 150)
	var job := w.jobs[site.cycle_id]
	var before := job.progress
	s.runner.set_speed(0)
	s.runner.submit_assignment(1, &"")
	s.runner.submit_assignment(2, &"")
	Jobs._advance(s, 350)
	if not before or job.progress != before or not w.reservations.has(job.id):
		return "Pause changed production."
	s.runner.set_speed(1)
	s.runner.step()
	if job.progress or site.cycle_id or not w.reservations.is_empty() or w.inventory(site.output_inventory_id).reserved_in_capacity \
			or s.inventory.get_available(site.input_inventory_id, &"wood") != 2 or not Storage._balanced(s):
		return "Interrupted cycle did not roll back."
	return ""


static func production_lab(scene: Node) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/production_lab.tscn") != OK:
		return "Cannot load lab."
	await tree.scene_changed
	var s: Session = tree.current_scene.get_node("GameSession")
	s.set_physics_process(false)
	var w := s.world
	Jobs._advance(s, 880)
	if w.buildings.size() != 2 or w.character(1).idle_reason != &"output_full" or w.character(2).idle_reason != &"output_full":
		return "Lab failed to fill both outputs."
	var key := InputEventKey.new()
	key.keycode = KEY_T
	key.shift_pressed = true
	key.pressed = true
	tree.current_scene.get_viewport().push_input(key, true)
	key.pressed = false
	tree.current_scene.get_viewport().push_input(key, true)
	Jobs._advance(s, 900)
	if s.inventory.get_available(w.warehouse_id, &"plank") != 4 or w.character(3).recovery_job_id or not Storage._balanced(s):
		return "Carrier stranded at workshop door."
	for site in w.buildings.values():
		if not site.cycle_id:
			return "Collection did not restart both workshops."
	return ""


static func production_reconfigure(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var first := s.production.create_source(&"tree", 2)
	var second := s.production.create_source(&"tree", 1)
	var site := _factory(s, &"logging_camp", 7, first)
	s.runner.submit_assignment(1, &"woodcutter", site.id)
	Jobs._advance(s, 180)
	var cycle := s.world.jobs[site.cycle_id]
	if cycle.progress == 0 or s.production.configure(site.id, &"saw_planks") or site.cycle_id != cycle.id:
		return "Invalid recipe interrupted an active cycle."
	if not s.production.configure(site.id, &"fell_tree", second) or site.cycle_id or cycle.progress \
			or not s.world.reservations.is_empty() or s.world.resource_nodes[first].reserved_by:
		return "Changing source did not cancel the old cycle."
	Jobs._advance(s, 400)
	if s.world.resource_nodes[first].remaining != 2 or s.world.resource_nodes[second].remaining != 0:
		return "Wrong resource charged after reconfiguration."
	return ""


static func extraction(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var source := s.production.create_source(&"tree", 1)
	var a := _factory(s, &"logging_camp", 7, source)
	var b := _factory(s, &"logging_camp", 14, source)
	if s.production.create_source(&"tree", -1) or s.production.configure(a.id, &"saw_planks") \
			or s.runner.submit_assignment(1, &"craftsman", a.id) != &"invalid_target":
		return "Invalid production configuration accepted."
	s.runner.submit_assignment(1, &"woodcutter", a.id)
	s.runner.submit_assignment(2, &"woodcutter", b.id)
	Jobs._advance(s, 180)
	var node := w.resource_nodes[source]
	if not a.cycle_id or b.cycle_id or node.reserved_by != a.cycle_id or node.remaining != 1:
		return "Contested tree not exclusively reserved."
	s.runner.submit_assignment(1, &"")
	Jobs._advance(s, 900)
	if node.remaining or node.reserved_by or not w.reservations.is_empty() or not w.inventory(a.output_inventory_id).stacks.is_empty() \
			or s.inventory.get_available(b.output_inventory_id, &"wood") != 2 or not Storage._balanced(s):
		return "Interrupted extraction lost or duplicated the tree."
	s.inventory.consume(b.output_inventory_id, &"wood", 2, &"export")
	Jobs._advance(s, 500)
	if w.character(2).idle_reason != &"depleted" or s.inventory.ledger_balance(&"wood") != 0:
		return "Exhausted node continued producing."
	return ""
