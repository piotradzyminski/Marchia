extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Session := Jobs.Session
const State := preload("res://scripts/core/world_state.gd")


# Operational fixture with an eight-plank input buffer, without running production.
static func _workshop(session: Session, x: int, need: int) -> State.BuildingState:
	if session.buildings.commit(&"warehouse", Vector2i(x, 4), 0) != &"accepted":
		return null
	var site := session.world.buildings[session.world.buildings.keys().back()]
	site.stage = &"operational"
	site.input_targets[&"plank"] = need
	return site


static func eco_t01(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var unit := s.world.character(1)
	var limits := {1:0, 3:0, 4:1, 7:1, 8:2, 10:2, 11:2, 12:3, 15:3, 16:4, 19:4, 20:5}
	for strength: int in limits:
		unit.strength = strength
		if unit.cargo_limit() != limits[strength]:
			return "Wrong limit for STR %d" % strength
	unit.strength = 3
	s.runner.submit_assignment(1, &"carrier", Jobs._site(s, 8))
	Jobs._advance(s, 30)
	if not s.world.jobs.is_empty() or not s.world.reservations.is_empty() or unit.idle_reason != &"insufficient_carry_capacity":
		return "Weak worker claimed a shipment."
	return ""


static func eco_t02(scene: Node) -> String:
	for strength in [10, 20]:
		var s := Jobs._setup(scene)
		var site := _workshop(s, 8, 5)
		s.inventory.consume(s.world.warehouse_id, &"plank", 10, &"export")
		s.world.character(1).strength = strength
		var trips: Array[int] = []
		s.runner.jobs.logistics.delivered.connect(func(_id: int, _dst: int, _item: StringName, amount: int): trips.append(amount))
		s.runner.submit_assignment(1, &"carrier", site.id)
		Jobs._advance(s, 1200)
		if trips != ([2, 2, 1] if strength == 10 else [5]) or s.inventory.get_available(site.input_inventory_id, &"plank") != 5 \
				or s.inventory.get_available(s.world.warehouse_id, &"plank") != 5 or not s.world.reservations.is_empty():
			return "Incorrect shipments %s" % str(trips)
	return ""


static func eco_t03(scene: Node) -> String:
	for scenario in [&"source", &"demand", &"full", &"load"]:
		var s := Jobs._setup(scene)
		var site := _workshop(s, 8, 2 if scenario == &"demand" else 10)
		var unit := s.world.character(1)
		unit.strength = 20
		if scenario == &"source":
			s.inventory.consume(s.world.warehouse_id, &"plank", 18, &"export")
		if scenario == &"full":
			s.inventory.add_stock(site.input_inventory_id, &"plank", 8, &"production")
		if scenario == &"load":
			s.inventory.initialize_backpack(1, 10, {&"plank": 3})
		s.runner.submit_assignment(1, &"carrier", site.id)
		Jobs._advance(s, 6)
		if scenario == &"full":
			if unit.active_job_id or not s.world.reservations.is_empty() or unit.idle_reason != &"output_full":
				return "Full destination did not block delivery."
		elif not unit.active_job_id or s.world.jobs[unit.active_job_id].amount != 2:
			return "Limit ignored: %s" % scenario
		elif scenario == &"load" and s.runner.jobs.logistics.free_cargo(unit) != 0:
			return "Incoming cargo was not counted."
	return ""


static func eco_t04(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var site := _workshop(s, 7, 0)
	var other := _workshop(s, 14, 4)
	other.priority = 100
	s.inventory.consume(s.world.warehouse_id, &"plank", 5, &"export")
	s.inventory.add_stock(site.input_inventory_id, &"plank", 1, &"production")
	site.output_inventory_id = s.inventory.create_storage(5, [&"material"], site.id)
	s.inventory.add_stock(site.output_inventory_id, &"plank", 3, &"production")
	s.runner.submit_assignment(1, &"carrier", s.world.warehouse_id)
	Jobs._advance(s, 6)
	if s.inventory.get_available(s.world.warehouse_id, &"plank") != 15 or s.world.inventory(site.output_inventory_id).reserved_out.get(&"plank") != 2:
		return "Output must be reserved before pickup."
	Jobs._advance(s, 900)
	if s.inventory.get_available(s.world.warehouse_id, &"plank") != 18 or s.inventory.get_available(site.input_inventory_id, &"plank") != 1 \
			or not s.world.inventory(other.input_inventory_id).stacks.is_empty() or not s.world.inventory(site.output_inventory_id).stacks.is_empty():
		return "Warehouse collection crossed assignment boundaries."
	return ""


static func eco_t05(scene: Node) -> String:
	var s := Jobs._setup(scene)
	var a := _workshop(s, 7, 3)
	var b := _workshop(s, 14, 5)
	b.priority = 100
	s.runner.submit_assignment(1, &"carrier", a.id)
	s.runner.submit_assignment(2, &"carrier")
	Jobs._advance(s, 900)
	if s.inventory.get_available(a.input_inventory_id, &"plank") != 3 or not s.world.inventory(b.input_inventory_id).stacks.is_empty():
		return "Foreign priority overrode assignment."
	s.runner.submit_assignment(1, &"carrier", b.id)
	Jobs._advance(s, 6)
	if s.world.assigned_workers.has(a.id) or not s.world.assigned_workers.get(b.id, {}).has(1) or not s.world.character(1).active_job_id:
		return "Reassignment left stale membership."
	return ""
