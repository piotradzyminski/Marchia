extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const State := preload("res://scripts/core/world_state.gd")
const Order := preload("res://scripts/core/command.gd")
const Jobs := preload("res://tests/job_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Gestures := preload("res://tests/selection_tests.gd")


static func _setup(scene: Node, kind: StringName = &"hut") -> Session:
	var session := Jobs._setup(scene)
	session.buildings.commit(kind, Vector2i(12, 4), 0)
	session.world.character(1).strength = 16
	session.runner.submit_assignment(1, &"carrier", session.world.buildings.keys().back())
	return session


static func _loaded(session: Session) -> State.JobState:
	var worker := session.world.character(1)
	for i in 200:
		session.runner.step()
		var job: State.JobState = session.world.jobs.get(worker.active_job_id)
		if job != null and job.loaded:
			return job
	return null


static func physical_delivery(scene: Node) -> String:
	var session := _setup(scene, &"warehouse")
	var world := session.world
	var runner := session.runner
	var worker := world.character(1)
	var site: State.BuildingState = world.buildings.values()[0]
	var buffer := world.inventory(site.input_inventory_id)
	var source := world.inventory(world.warehouse_id)
	var events: Array[int] = []
	runner.jobs.logistics.delivered.connect(func(id: int, _dst: int, _item: StringName, amount: int):
		if amount == 4 and not world.reservations.has(id):
			events.append(id))
	Jobs._advance(session, 6)
	var pack := world.inventory(worker.inventory_id)
	if runner.jobs.logistics.pickup(world.jobs[worker.active_job_id], worker) != &"invalid_pickup":
		return "Accepted remote pickup."
	if source.stacks[&"plank"] != 20 or source.reserved_out.get(&"plank") != 4 \
			or pack.reserved_in_capacity != 4 or buffer.reserved_in_capacity != 4:
		return "Claim did not reserve all three locations."
	var previous := 20
	var received := 0
	for tick in 1000:
		runner.step()
		if not Storage._balanced(session) or world.reservations.size() > 1:
			return "Physical balance or duplicate booking at tick %d." % tick
		if source.stacks[&"plank"] != previous:
			if worker.position_xz.distance_to(session.navigation.cell_to_world(world.warehouse_access)) > 0.001:
				return "Pickup outside depot."
			previous = source.stacks[&"plank"]
			if pack.stacks.get(&"plank") != 4 or session.inventory.get_available(pack.id, &"plank") != 0:
				return "Unlocked cargo."
			if runner.jobs.logistics.unload(world.jobs[worker.active_job_id], worker, false) != &"invalid_delivery":
				return "Accepted remote unload."
			if session.inventory.consume(pack.id, &"plank", 1, &"construction") != &"insufficient_stock":
				return "Consumed in-transit cargo."
		if received != buffer.stacks.get(&"plank", 0):
			if not site.cells.any(func(cell: Vector2i) -> bool: return worker.position_xz.distance_to(session.navigation.cell_to_world(cell)) <= 1.001):
				return "Remote delivery."
			received = buffer.stacks[&"plank"]
	if received != 8 or previous != 12 or events.size() != 2 or events[0] == events[1]:
		return "Expected two completed trips, got %s, received %d." % [events, received]
	if not pack.stacks.is_empty() or not world.reservations.is_empty() or site.stage != &"waiting_materials":
		return "Lingering cargo, claims or premature construction."
	return ""


static func delivery_interrupt(scene: Node) -> String:
	var session := _setup(scene)
	var runner := session.runner
	var world := session.world
	var worker := world.character(1)
	Jobs._advance(session, 9)
	runner.submit(Order.new(1, &"hold", [1], Vector2.ZERO))
	runner.step()
	if not world.reservations.is_empty() or session.inventory.get_available(world.warehouse_id, &"plank") != 20:
		return "Interruption before pickup leaked a booking."
	runner.submit(Order.new(1, &"stop", [1], Vector2.ZERO))
	var job := _loaded(session)
	if job == null:
		return "No pickup after resuming."
	Jobs._advance(session, 36)
	var pack := world.inventory(worker.inventory_id)
	var buffer := world.inventory(job.buffer_id)
	runner.submit(Order.new(1, &"hold", [1], Vector2.ZERO))
	Jobs._advance(session, 30)
	if job.phase != &"recovery" or buffer.reserved_in_capacity or pack.reserved_out.get(&"plank") != 4:
		return "Lost hold cargo or destination capacity."
	if session.inventory.add_stock(world.warehouse_id, &"plank", 4, &"import") != &"accepted":
		return "Cannot fill depot."
	runner.submit_assignment(1, &"")
	runner.submit(Order.new(1, &"stop", [1], Vector2.ZERO))
	Jobs._advance(session, 30)
	if job.failure_reason != &"return_full" or pack.stacks.get(&"plank") != 4 or not Storage._balanced(session):
		return "Cargo disappeared with full return store."
	session.inventory.consume(world.warehouse_id, &"plank", 4, &"export")
	Jobs._advance(session, 240)
	if not pack.stacks.is_empty() or not world.reservations.is_empty() or worker.recovery_job_id:
		return "Return did not clear cargo."
	if worker.position_xz.distance_to(session.navigation.cell_to_world(world.warehouse_access)) > 0.001 \
			or session.inventory.get_available(world.warehouse_id, &"plank") != 20 or not Storage._balanced(session):
		return "Return did not reach depot."
	return ""


static func delivery_loss(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	var job := _loaded(session)
	if job == null:
		return "No delivery."
	Jobs._advance(session, 40)
	world.buildings[job.destination_id].stage = &"cancelled"
	Jobs._advance(session, 3)
	if world.inventory(job.buffer_id).reserved_in_capacity or not job.loaded or not Storage._balanced(session):
		return "Lost site corrupted cargo."
	Jobs._advance(session, 180)
	if job.phase != &"cancelled" or not world.reservations.is_empty() or session.inventory.get_available(world.warehouse_id, &"plank") != 20:
		return "Lost site did not trigger physical return."
	return ""


static func delivery_death(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	var unit := world.character(1)
	session.inventory.initialize_backpack(1, 6, {&"shield": 1})
	var pack := unit.inventory_id
	session.inventory.equip(1, pack, &"shield", &"off_hand")
	var job := _loaded(session)
	if job == null:
		return "Pickup failed."
	Jobs._advance(session, 15)
	unit.alive = false
	session.runner.step()
	if not world.reservations.is_empty() or unit.inventory_id or not unit.equipment.is_empty():
		return "Dead carrier retained claim or equipment."
	if world.recovery_points.get(pack) != unit.position_xz or world.inventory(pack).stacks.get(&"plank") != 4 \
			or world.inventory(pack).stacks.get(&"shield") != 1 or not Storage._balanced(session):
		return "Recovery point lost stock."
	return ""


static func delivery_blocked(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	var site: State.BuildingState = world.buildings.values()[0]
	var buffer := world.inventory(site.input_inventory_id)
	session.inventory.add_stock(buffer.id, &"plank", 4, &"import")
	Jobs._advance(session, 30)
	if not world.jobs.is_empty() or not world.reservations.is_empty():
		return "Full site requested a delivery."
	session.inventory.consume(buffer.id, &"plank", 4, &"export")
	var wall: Array[Vector2i] = []
	for y in 14:
		wall.append(Vector2i(7, y))
	session.navigation.set_footprint(-1, wall)
	var job := _loaded(session)
	if job == null:
		return "No pickup before blocked route."
	Jobs._advance(session, 600)
	if job.phase != &"blocked" or job.failure_reason != &"no_path" or job.failed_attempts != 3:
		return "Repeated unreachable delivery without waiting for navigation change."
	if not buffer.stacks.is_empty() or not world.reservations.is_empty() or not Storage._balanced(session):
		return "Failed route leaked cargo."
	session.navigation.set_footprint(-1, [], false)
	Jobs._advance(session, 350)
	if buffer.stacks.get(&"plank") != 4 or job.phase != &"complete" or not Storage._balanced(session):
		return "Delivery did not resume after opening route."
	return ""


static func delivery_competition(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	var runner := session.runner
	var site: State.BuildingState = world.buildings.values()[0]
	runner.submit_assignment(2, &"carrier", site.id)
	Jobs._advance(session, 6)
	var job := runner.jobs.at_station(&"delivery", site.id)
	if job == null or world.jobs.size() != 1 or world.reservations.size() != 1 or world.character(2).active_job_id:
		return "Two workers claimed one shortage."
	if not runner.jobs.cancel(job.id) or not world.reservations.is_empty():
		return "Cancel before pickup kept reservations."
	var second := _loaded(session)
	if second == null:
		return "Released demand never reopened."
	var unit := world.character(second.worker_id)
	var pack := world.inventory(unit.inventory_id)
	Jobs._advance(session, 18)
	if not runner.jobs.cancel(second.id) or runner.jobs.cancel(second.id):
		return "Loaded cancellation was not idempotent."
	if pack.reserved_out.get(&"plank") != 4 or world.inventory(site.input_inventory_id).reserved_in_capacity:
		return "Loaded cancellation lost cargo lock."
	site.stage = &"cancelled"
	Jobs._advance(session, 120)
	if not pack.stacks.is_empty() or not world.reservations.is_empty() or not Storage._balanced(session):
		return "Cancelled cargo not returned."
	return ""


static func delivery_capacity(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	session.inventory.initialize_backpack(1, 3, {&"plank": 1})
	var job := _loaded(session)
	if job == null or job.amount != 2:
		return "Ignored existing backpack load."
	var pack := world.inventory(world.character(1).inventory_id)
	if session.inventory.get_available(pack.id, &"plank") != 1:
		return "Locked personal stock."
	session.runner.set_speed(0)
	var point := world.character(1).position_xz
	Jobs._advance(session, 100)
	if world.character(1).position_xz != point or pack.stacks.get(&"plank") != 3:
		return "Paused carrier advanced."
	session.runner.set_speed(1)
	Jobs._advance(session, 900)
	if world.inventory(job.buffer_id).stacks.get(&"plank") != 4 or pack.stacks.get(&"plank") != 1 or not Storage._balanced(session):
		return "Personal stock consumed or incorrect partial shipments."
	return ""


static func delivery_shortcut(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	session.set_physics_process(false)
	var view := scene.get_viewport()
	Gestures._key(view, KEY_B)
	var at := view.get_camera_3d().unproject_position(Vector3(5.5, 0, 4.5))
	Gestures._gesture(view, at, at)
	session.runner.step()
	Gestures._key(view, KEY_J)
	session.runner.step()
	Gestures._key(view, KEY_T)
	await scene.get_tree().process_frame
	var site: State.BuildingState = session.world.buildings.values()[0]
	for expected in [2, 4]:
		for tick in 500:
			session.runner.step()
			if session.inventory.get_available(site.input_inventory_id, &"plank") >= expected:
				break
		if session.inventory.get_available(site.input_inventory_id, &"plank") != expected:
			return "T delivery missing at %d planks." % expected
	if session.inventory.get_available(site.input_inventory_id, &"plank") != 4:
		return "T did not dispatch the carrier."
	return ""


static func bounded_history(scene: Node) -> String:
	var s := _setup(scene)
	var trip := _loaded(s)
	if trip == null:
		return "Expected an active delivery."
	var jobs := s.runner.jobs
	var last := 0
	for i in jobs.HISTORY_LIMIT * 2:
		var id := jobs.post(&"depot_check", s.world.warehouse_id, 1)
		if id <= last or not jobs.cancel(id):
			return "Invalid job history sequence."
		last = id
	if s.world.jobs.size() != jobs.HISTORY_LIMIT + 1 or not s.world.jobs.has(last):
		return "History did not keep the latest terminal records."
	if not s.world.jobs.has(trip.id) or not s.world.reservations.has(trip.id):
		return "History eviction removed live cargo."
	Jobs._advance(s, 600)
	if trip.phase != &"complete" or s.world.reservations.has(trip.id) or s.world.jobs.size() != jobs.HISTORY_LIMIT:
		return "Delivery failed after history rotation."
	return ""
