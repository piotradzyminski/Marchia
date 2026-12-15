extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Gestures := preload("res://tests/selection_tests.gd")
const Session := Jobs.Session



static func partial_build(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var older := Jobs._site(s, 5)
	var newest := Jobs._site(s, 12)
	var site := w.buildings[newest]
	s.inventory.consume(w.warehouse_id, &"plank", 18, &"export")
	s.runner.submit_assignment(1, &"builder")
	Jobs._advance(s, 1200)
	if w.character(1).assignment != newest or site.work_done != 75 or w.buildings[older].work_done or not Storage._balanced(s):
		return "Newest site must stop at half progress."
	s.inventory.add_stock(w.warehouse_id, &"plank", 2, &"import")
	Jobs._advance(s, 1200)
	if site.stage != &"operational" or w.character(1).assignment != older or not Storage._balanced(s):
		return "Builder failed to resume or move on."
	return ""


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
			if not site.cells.any(func(cell: Vector2i) -> bool: return unit.position_xz.distance_to(s.navigation.cell_to_world(cell)) <= 1.001):
				return "Work started remotely."
			break
	if not loaded or not site.work_done or site.stage != &"constructing" or store.stacks.get(&"plank") != 2 \
			or store.reserved_out.get(&"plank") != 2 or s.inventory.ledger_balance(&"plank") != 20:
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
	if w.buildings.has(site.id) or not w.recovery_points.has(buffer.id) or buffer.stacks.get(&"plank") != 2 \
			or not w.reservations.is_empty() or w.assigned_workers.has(site.id) or not s.navigation.is_walkable(s.navigation.cell_to_world(site.cell)) \
			or s.inventory.get_available(w.warehouse_id, &"plank") != 18 or s.runner.submit_cancel_building(site.id) != &"invalid_target":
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
	var mill := preload("res://tests/production_tests.gd")._factory(s, &"sawmill", 5)
	s.inventory.add_stock(mill.output_inventory_id, &"plank", 4, &"import")
	for id in w.character_ids():
		if s.runner.submit_assignment(id, &"carrier", site.id) != &"accepted":
			return "Completed warehouse rejected a carrier."
	Jobs._advance(s, 1000)
	if w.assigned_workers[site.id].size() != 2 or s.inventory.get_available(buffer.id, &"plank") != 4:
		return "Warehouse failed to receive goods with two assigned carriers."
	s.inventory.consume(w.warehouse_id, &"plank", 12, &"export")
	var hut := Jobs._site(s, 9)
	s.runner.submit_assignment(2, &"carrier", hut)
	Jobs._advance(s, 1000)
	if s.inventory.get_available(w.buildings[hut].input_inventory_id, &"plank") != 4 or not Storage._balanced(s):
		return "Built warehouse failed to supply construction."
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


static func shared_work(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var id := Jobs._site(s, 9)
	var site := w.buildings[id]
	s.runner.submit_assignment(1, &"carrier", w.warehouse_id)
	Jobs._advance(s, 900)
	if s.inventory.get_available(site.input_inventory_id, &"plank") != 4:
		return "Idle depot worker did not supply the plan."
	for worker in [1, 2]:
		s.runner.submit_assignment(worker, &"builder", id)
	var fast := false
	for tick in 600:
		var before := site.work_done
		s.runner.step()
		if site.work_done - before > s.runner.jobs.WORK_INTERVAL:
			fast = true
	if not fast or site.stage != &"operational" or not Storage._balanced(s):
		return "Builders failed to combine work."
	return ""


static func farmers(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	s.buildings.commit(&"field", Vector2i(8, 4), 0)
	var site: Session.State.BuildingState = w.buildings.values()[0]
	site.stage = &"operational"
	s.production.configure(site.id, &"harvest_grain")
	for cell in site.cells:
		if not site.entrances.is_empty() or not s.navigation.is_walkable(s.navigation.cell_to_world(cell)):
			return "Blocked field."
	var third := w.create_character(Vector2(1.5, 8.5))
	s.runner.set_speed(0)
	for worker in [1, 2]:
		s.runner.submit_assignment(worker, &"farmer", site.id)
	if s.runner.submit_assignment(third, &"farmer", site.id) != &"occupied":
		return "Third queued farmer accepted."
	s.runner.set_speed(1)
	Jobs._advance(s, 220)
	if s.runner.submit_assignment(third, &"farmer", site.id) != &"occupied":
		return "Third farmer accepted."
	for worker in [1, 2]:
		if not site.cells.has(s.navigation.world_to_cell(w.character(worker).position_xz)):
			return "Farmer outside field."
	Jobs._advance(s, 250)
	if s.inventory.get_available(site.output_inventory_id, &"grain") != 4 or not Storage._balanced(s):
		return "Combined harvest missing."
	s.inventory.consume(w.warehouse_id, &"plank", 10, &"export")
	s.runner.submit_assignment(third, &"carrier", site.id)
	Jobs._advance(s, 500)
	if s.inventory.get_available(w.warehouse_id, &"grain") < 4:
		return "Field carrier failed to collect grain."
	return ""


static func warehouse_upgrade(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := preload("res://tests/food_chain_tests.gd")._open(s, &"warehouse", 9)
	var original := site.input_inventory_id
	s.inventory.add_stock(original, &"wood", 7, &"import")
	s.runner.submit_upgrade(site.id)
	Jobs._advance(s, 120)
	if site.level != 1 or site.work_done or site.stage != &"waiting_materials" or site.input_inventory_id == original:
		return "Upgrade did not isolate stored goods."
	s.runner.submit_assignment(1, &"carrier", site.id)
	Jobs._advance(s, 1400)
	if site.work_done or s.inventory.get_available(site.input_inventory_id, &"plank") != 8:
		return "Upgrade advanced without a builder or missed delivery."
	s.runner.submit_assignment(2, &"builder", site.id)
	Jobs._advance(s, 1000)
	if site.level != 2 or site.input_inventory_id != original or s.world.inventory(original).capacity != 750 \
			or s.inventory.get_available(original, &"wood") != 7 or s.inventory.ledger_balance(&"plank") != 12 or not Storage._balanced(s):
		return "Warehouse failed to preserve stock and expand."
	for item: StringName in [&"wood", &"water", &"grain", &"flour", &"bread"]:
		var amount := 150 - s.inventory.get_available(original, item)
		if s.inventory.add_stock(original, item, amount, &"import") != &"accepted":
			return "Expanded capacity cannot be used."
	if s.inventory.space_for(original, &"plank") or s.world.inventory(original).used_capacity != 750 or not Storage._balanced(s):
		return "Warehouse exceeded 750 units."
	return ""


static func mill_upgrade(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := preload("res://tests/food_chain_tests.gd")._open(s, &"mill", 9)
	var input := site.input_inventory_id
	var output := site.output_inventory_id
	s.inventory.add_stock(input, &"grain", 4, &"import")
	s.runner.submit_assignment(1, &"miller", site.id)
	Jobs._advance(s, 180)
	if not site.cycle_id or s.runner.submit_assignment(2, &"miller", site.id) != &"occupied":
		return "Mill I did not enforce one miller."
	s.runner.submit_upgrade(site.id)
	s.runner.step()
	if site.cycle_id or s.inventory.get_available(input, &"grain") != 4:
		return "Upgrade failed to release production inputs."
	s.runner.submit_assignment(2, &"builder", site.id)
	for tick in 1800:
		s.runner.step()
		if site.level == 2:
			break
	if site.level != 2 or site.output_inventory_id != output or s.world.character(1).assignment != site.id:
		return "Lost mill or worker."
	if s.runner.submit_assignment(2, &"miller", site.id) != &"accepted":
		return "Mill II refused second miller."
	s.runner.step()
	var third := s.world.create_character(Vector2(1.5, 9.5))
	if s.runner.submit_assignment(third, &"miller", site.id) != &"occupied":
		return "Mill II accepted third miller."
	Jobs._advance(s, 250)
	if s.inventory.get_available(output, &"flour") != 4 or s.inventory.ledger_balance(&"grain") != 0 or not Storage._balanced(s):
		return "Millers did not finish one shared batch."
	return ""


static func parallel_sites(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var w := s.world
	var older := Jobs._site(s, 6)
	s.runner.submit_plan(&"field", Vector2i(12, 4), 0)
	s.runner.step()
	var field: int = w.buildings.keys().back()
	for id in [1, 2]:
		s.runner.submit_assignment(id, &"builder")
	Jobs._advance(s, 6)
	var first := w.character(1)
	var second := w.character(2)
	if first.assignment != field or second.assignment != older or not first.automatic_site:
		return "Builders did not split across the field and the hut."
	var simultaneous := false
	for tick in 1500:
		s.runner.step()
		if w.buildings[field].stage != &"operational" and w.buildings[older].stage != &"operational":
			if w.inventory(w.buildings[field].input_inventory_id).used_capacity and w.inventory(w.buildings[older].input_inventory_id).used_capacity:
				simultaneous = true
	if not simultaneous or w.buildings[field].stage != &"operational" or w.buildings[older].stage != &"operational":
		return "Parallel sites did not receive independent deliveries."
	var manual := Jobs._site(s, 9)
	Jobs._advance(s, 6)
	s.runner.submit_assignment(1, &"builder")
	s.runner.submit_assignment(2, &"builder", manual)
	Jobs._advance(s, 36)
	if first.assignment or not first.waiting_for_site or second.automatic_site or second.assignment != manual:
		return "Manual detach or manual pin was overwritten."
	s.runner.submit_assignment(1, &"builder", manual)
	Jobs._advance(s, 6)
	if first.assignment != manual or first.waiting_for_site or not Storage._balanced(s):
		return "Could not manually assign detached builder."
	return ""
