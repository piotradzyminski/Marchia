extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Gestures := preload("res://tests/selection_tests.gd")
const Session := Jobs.Session



static func eco_t06(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var site := w.buildings[Jobs._site(s, 9)]
	var store := w.inventory(site.input_inventory_id)
	var events: Array[int] = []
	s.buildings.completed.connect(func(id: int): events.append(id))
	Jobs._advance(s, 180)
	if site.work_done or site.stage != &"waiting_materials":
		return "Unstaffed site advanced."
	s.runner.submit_assignment(1, &"builder", site.id)
	var loaded := false
	for tick in 1000:
		s.runner.step()
		var unit := w.character(1)
		if unit.inventory_id and s.inventory.material_load(unit.inventory_id) and not w.inventory(unit.inventory_id).stacks.is_empty():
			loaded = true
		if site.work_done:
			if not unit.position_xz.is_equal_approx(s.navigation.cell_to_world(site.entrances[0])):
				return "Work started remotely."
			break
	if not loaded or not site.work_done or site.stage != &"constructing" or store.stacks.get(&"plank") != 4 \
			or store.reserved_out.get(&"plank") != 4 or s.inventory.ledger_balance(&"plank") != 20:
		return "Builder failed to supply and lock the complete cost."
	var before := site.work_done
	s.runner.submit_assignment(1, &"")
	Jobs._advance(s, 210)
	if site.work_done != before or not w.reservations.has(site.id):
		return "Work continued or materials unlocked without builder."
	s.runner.submit_assignment(2, &"builder", site.id)
	Jobs._advance(s, 600)
	if events != [site.id] or site.stage != &"operational" or w.buildings[site.id] != site or not store.stacks.is_empty() \
			or s.inventory.ledger_balance(&"plank") != 16 or not w.reservations.is_empty() or not Storage._balanced(s):
		return "Completion %s %s %d %s %s %d" % [events, site.stage, site.work_done, store.stacks, w.reservations.keys(), s.inventory.ledger_balance(&"plank")]
	if s.runner.submit_cancel_building(site.id) != &"invalid_target" or s.buildings.advance_work(site.id, 1):
		return "Completed building accepted cancellation or repeated work."
	return ""


static func eco_t07(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var third := w.create_character(Vector2(2.5, 8.5))
	var site := w.buildings[Jobs._site(s, 12)]
	var store := w.inventory(site.input_inventory_id)
	w.character(1).strength = 4
	w.character(2).strength = 4
	s.runner.submit_assignment(1, &"builder", site.id)
	s.runner.submit_assignment(2, &"builder", site.id)
	s.runner.submit_assignment(third, &"carrier", site.id)
	Jobs._advance(s, 6)
	if w.reservations.size() != 3 or store.reserved_in.get(&"plank") != 4 or s.inventory.get_available(w.warehouse_id, &"plank") != 16:
		return "Three simultaneous claims must split 1+1+2."
	var simultaneous := false
	for tick in 800:
		s.runner.step()
		var count := 0
		for id in w.character_ids():
			var job: Session.State.JobState = w.jobs.get(w.character(id).active_job_id)
			if job != null and job.loaded:
				count += 1
		simultaneous = simultaneous or count == 3
		if store.stacks.get(&"plank", 0) + store.reserved_in.get(&"plank", 0) > 4 or not Storage._balanced(s):
			return "Oversupply or broken ledger."
		if site.stage == &"operational":
			break
	if not simultaneous or site.stage != &"operational" or s.inventory.ledger_balance(&"plank") != 16:
		return "Concurrent %s %s %d %d" % [simultaneous, site.stage, site.work_done, s.inventory.ledger_balance(&"plank")]
	return ""


static func cancel_work(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var site := w.buildings[Jobs._site(s, 9)]
	var buffer := w.inventory(site.input_inventory_id)
	s.runner.submit_assignment(1, &"builder", site.id)
	for tick in 1000:
		s.runner.step()
		if site.work_done:
			break
	if not site.work_done:
		return "No construction to cancel."
	s.runner.set_speed(0)
	s.runner.submit_cancel_building(site.id)
	Jobs._advance(s, 50)
	if site.stage != &"constructing" or not w.reservations.has(site.id):
		return "Cancellation bypassed pause."
	s.runner.set_speed(1)
	s.runner.step()
	if w.buildings.has(site.id) or not w.recovery_points.has(buffer.id) or buffer.stacks.get(&"plank") != 4 \
			or not w.reservations.is_empty() or w.assigned_workers.has(site.id) or not s.navigation.is_walkable(s.navigation.cell_to_world(site.cell)) \
			or s.inventory.get_available(w.warehouse_id, &"plank") != 16 or s.runner.submit_cancel_building(site.id) != &"invalid_target":
		return "Cancellation failed to release site or teleported stock."
	s.runner.submit_assignment(2, &"carrier", w.warehouse_id)
	Jobs._advance(s, 1000)
	if not buffer.stacks.is_empty() or w.recovery_points.has(buffer.id) or not w.salvage_sites.is_empty() \
			or s.inventory.get_available(w.warehouse_id, &"plank") != 20 or not Storage._balanced(s):
		return "Salvage %s %s %s %s %d" % [buffer.stacks, w.recovery_points, w.character(2).idle_reason, w.salvage_sites.keys(), s.inventory.get_available(w.warehouse_id, &"plank")]
	return ""


static func cancel_trips(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var site := w.buildings[Jobs._site(s, 12)]
	for id in w.character_ids():
		s.runner.submit_assignment(id, &"carrier", site.id)
	for tick in 200:
		s.runner.step()
		if w.inventory(w.warehouse_id).stacks.get(&"plank") == 18:
			break
	if w.inventory(w.warehouse_id).stacks.get(&"plank") != 18 or w.reservations.size() != 2:
		return "Expected one loaded and one incoming worker."
	s.runner.submit_cancel_building(site.id)
	s.runner.step()
	if w.inventory(site.input_inventory_id).reserved_in_capacity or w.inventory(w.warehouse_id).stacks.get(&"plank") != 18:
		return "Stale reservation or instant return."
	Jobs._advance(s, 500)
	if not w.reservations.is_empty() or s.inventory.get_available(w.warehouse_id, &"plank") != 20 or not Storage._balanced(s):
		return "Interrupted workers failed to return stock."
	return ""


static func warehouse_crews(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	s.buildings.commit(&"warehouse", Vector2i(12, 4), 0)
	var site: Session.State.BuildingState = w.buildings.values()[0]
	var buffer := w.inventory(site.input_inventory_id)
	for id in w.character_ids():
		s.runner.submit_assignment(id, &"carrier", site.id)
	Jobs._advance(s, 1500)
	if buffer.stacks.get(&"plank") != 8 or site.work_done or site.stage != &"waiting_materials" or not w.reservations.is_empty():
		return "Repeated deliveries failed or carriers built without a builder."
	s.runner.submit_assignment(2, &"builder", site.id)
	Jobs._advance(s, 450)
	if site.stage != &"operational" or site.work_done != 300 or s.inventory.ledger_balance(&"plank") != 12 or not Storage._balanced(s):
		return "Warehouse failed to complete after delivery."
	return ""


static func build_shortcuts(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var view := scene.get_viewport()
	Gestures._key(view, KEY_B)
	var at := view.get_camera_3d().unproject_position(Vector3(5.5, 0, 4.5))
	Gestures._gesture(view, at, at)
	s.runner.step()
	Gestures._key(view, KEY_K)
	Jobs._advance(s, 6)
	if s.world.reservations.size() != 2:
		return "K did not dispatch two builders."
	Gestures._key(view, KEY_DELETE)
	s.runner.step()
	if not s.world.buildings.is_empty() or not s.world.reservations.is_empty():
		return "Delete did not cancel both claims."
	Gestures._gesture(view, at, at)
	s.runner.step()
	Gestures._key(view, KEY_J)
	s.runner.step()
	Gestures._key(view, KEY_K)
	Jobs._advance(s, 1400)
	if s.world.buildings.size() != 1 or s.world.buildings.values()[0].stage != &"operational" or not Storage._balanced(s):
		return "K did not complete the replacement plan."
	return ""
