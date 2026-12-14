extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Order := preload("res://scripts/core/command.gd")
const Gestures := preload("res://tests/selection_tests.gd")


static func _setup(scene: Node) -> Session:
	var session: Session = scene.get_node("GameSession")
	session.obstacles.clear()
	session.map_bounds = Rect2i(0, 0, 20, 14)
	session.initial_positions = PackedVector2Array([Vector2(2.5, 6.5), Vector2(1.5, 9.5)])
	session.starting_depot = Vector2(1.5, 1.5)
	session.starting_planks = 20
	session.new_game()
	return session


static func _site(session: Session, x: int) -> int:
	if session.buildings.commit(&"hut", Vector2i(x, 4), 0) != &"accepted":
		return 0
	return session.world.buildings.keys().back()


static func _advance(session: Session, ticks: int) -> void:
	for i in ticks:
		session.runner.step()


static func workstation(scene: Node) -> String:
	var session := _setup(scene)
	var runner := session.runner
	var site := _site(session, 10)
	var unit := session.world.character(1)
	var id := runner.jobs.post(&"site_check", site, 15)
	if not id or runner.jobs.post(&"site_check", site, 30) or runner.jobs.post(&"site_check", 999, 30):
		return "Station was duplicated or invalid target accepted."
	var job := session.world.jobs[id]
	if runner.submit_assignment(1, &"unknown") != &"invalid_profession" \
			or runner.submit_assignment(1, &"carrier", site + 999) != &"invalid_target":
		return "Invalid profession or destination accepted."
	runner.set_speed(0)
	runner.submit_assignment(1, &"builder", site)
	runner.submit_assignment(2, &"builder", site)
	_advance(session, 30)
	if unit.profession_id != &"" or job.worker_id:
		return "Assignment bypassed pause."
	runner.set_speed(1)
	_advance(session, 6)
	if unit.active_job_id != id or session.world.character(2).active_job_id or job.worker_id != 1:
		return "Non-exclusive claim."
	var target := session.navigation.cell_to_world(job.station)
	for tick in 250:
		var before := unit.position_xz
		runner.step()
		if before.distance_to(unit.position_xz) > 0.0801:
			return "Worker teleported."
		if job.progress > 0 and not unit.position_xz.is_equal_approx(target):
			return "Remote progress."
		if job.phase == &"working":
			break
	if job.phase != &"working" or job.progress or unit.order_queue.size():
		return "Work did not start at the station."
	_advance(session, 6)
	if job.progress != 6:
		return "Incorrect elapsed work ticks."
	runner.set_speed(0)
	_advance(session, 50)
	if job.progress != 6:
		return "Work continued during pause."
	runner.set_speed(1)
	_advance(session, 9)
	if job.phase != &"complete" or job.progress != 15 or unit.active_job_id or job.worker_id:
		return "Incorrect completion."
	if session.world.buildings[site].stage != &"waiting_materials" or session.inventory.ledger_balance(&"plank") != 20:
		return "Check performed construction or consumed materials."
	return ""


static func direct_priority(scene: Node) -> String:
	var session := _setup(scene)
	var runner := session.runner
	var site := _site(session, 9)
	var unit := session.world.character(1)
	var id := runner.jobs.post(&"site_check", site, 120)
	var job := session.world.jobs[id]
	runner.submit_assignment(1, &"builder")
	_advance(session, 20)
	if not unit.active_job_id or runner.path_for(1).priority != 0:
		return "Work path priority missing."
	runner.submit(Order.new(1, &"move", [1], Vector2(3.5, 10.5), &"append"))
	runner.step()
	if unit.active_job_id or job.worker_id or unit.order_queue.size() != 1 or runner.path_for(1).priority != 1:
		return "Player order did not replace routine movement."
	var visited := false
	for i in 300:
		runner.step()
		if unit.position_xz.is_equal_approx(Vector2(3.5, 10.5)):
			visited = true
		if job.progress > 0:
			break
	if not visited or job.progress == 0:
		return "Failed direct detour or return to work."
	var before := job.progress
	runner.submit(Order.new(1, &"hold", [1], Vector2.ZERO))
	_advance(session, 60)
	if job.progress != before or job.worker_id or unit.active_job_id or unit.movement_status != &"holding":
		return "AI cancelled hold."
	runner.submit(Order.new(1, &"stop", [1], Vector2.ZERO))
	_advance(session, 180)
	if job.phase != &"complete":
		return "Work did not resume after hold ended."
	return ""


static func job_board(scene: Node) -> String:
	var session := _setup(scene)
	var runner := session.runner
	var a := _site(session, 5)
	var b := _site(session, 10)
	var c := _site(session, 15)
	var first := runner.jobs.post(&"site_check", c, 30)
	runner.step()
	var next := runner.jobs.post(&"site_check", b, 30)
	var nearest := runner.jobs.post(&"site_check", a, 30)
	var unit := session.world.character(1)
	runner.submit_assignment(1, &"builder")
	_advance(session, 5)
	if unit.active_job_id != first:
		return "Older task lost."
	runner.jobs.cancel(first)
	_advance(session, 6)
	if unit.active_job_id != nearest:
		return "Distance tie-break failed."
	runner.jobs.cancel(nearest)
	var urgent := runner.jobs.post(&"site_check", c, 30, 2)
	_advance(session, 6)
	if unit.active_job_id != urgent:
		return "Higher priority task lost."
	runner.submit_assignment(1, &"builder", b)
	_advance(session, 6)
	if unit.active_job_id != next or session.world.jobs[urgent].worker_id != 0:
		return "Explicit station assignment ignored."
	session.inventory.initialize_backpack(1, 2, {&"plank": 1})
	var pack := unit.inventory_id
	session.inventory.consume(session.world.warehouse_id, &"plank", 20, &"export")
	runner.submit_assignment(1, &"carrier", session.world.warehouse_id)
	_advance(session, 6)
	if unit != session.world.character(1) or unit.previous_profession_id != &"builder" or unit.active_job_id:
		return "Assignment changed identity or retained old work."
	if unit.inventory_id != pack or session.inventory.get_available(pack, &"plank") != 1:
		return "Assignment changed stock."
	var depot := runner.jobs.post(&"depot_check", session.world.warehouse_id, 12)
	_advance(session, 180)
	if session.world.jobs[depot].phase != &"complete" or session.world.jobs[next].worker_id:
		return "Wrong profession claimed task."
	return ""


static func job_cleanup(scene: Node) -> String:
	var session := _setup(scene)
	var site := _site(session, 10)
	var runner := session.runner
	var id := runner.jobs.post(&"site_check", site, 30)
	var job := session.world.jobs[id]
	var wall: Array[Vector2i] = []
	for y in 14:
		wall.append(Vector2i(7, y))
	session.navigation.set_footprint(-1, wall)
	runner.submit_assignment(1, &"builder")
	_advance(session, 30)
	if job.phase != &"blocked" or job.worker_id or job.failure_reason != &"no_path" or job.progress:
		return "Unreachable job did not release its worker."
	_advance(session, 450)
	if job.phase != &"blocked" or job.failed_attempts != runner.jobs.MAX_ATTEMPTS or runner.path_for(1) != null:
		return "Unreachable job did not stop retrying."
	session.navigation.set_footprint(-1, [], false)
	_advance(session, 90)
	if job.worker_id != 1:
		return "No retry after route restored."
	if not session.remove_character(1) or job.worker_id != 0 or runner.path_for(1) != null:
		return "Removed worker retained claim or path."
	runner.submit_assignment(2, &"builder")
	_advance(session, 6)
	if job.worker_id != 2:
		return "Replacement did not claim job."
	session.world.character(2).alive = false
	runner.step()
	if job.worker_id or job.progress or session.world.character(2).active_job_id:
		return "Dead worker retained claim."
	if not runner.jobs.cancel(id) or runner.jobs.cancel(id):
		return "Cancellation did not commit once."
	session.new_game()
	if not session.world.jobs.is_empty():
		return "Jobs leaked across new game."
	return ""


static func claim_timeout(scene: Node) -> String:
	var session := _setup(scene)
	var site := _site(session, 10)
	var runner := session.runner
	var id := runner.jobs.post(&"site_check", site, 12)
	var job := session.world.jobs[id]
	runner.submit_assignment(1, &"builder")
	_advance(session, 6)
	if job.worker_id != 1:
		return "Missing claim."
	# Isolate the watchdog by withholding movement updates for a stalled path.
	for i in runner.jobs.STALL_TICKS:
		session.world.tick += 1
		runner.jobs.work()
	if job.worker_id or job.failure_reason != &"timeout" or runner.path_for(1) != null:
		return "Stale claim retained its path."
	session.world.buildings[site].stage = &"cancelled"
	_advance(session, 6)
	if job.phase != &"cancelled" or job.failure_reason != &"invalid_target":
		return "Lost target still scheduled."
	return ""


static func job_shortcut(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	session.set_physics_process(false)
	var view := scene.get_viewport()
	Gestures._key(view, KEY_B)
	var point := view.get_camera_3d().unproject_position(Vector3(5.5, 0, 4.5))
	Gestures._gesture(view, point, point)
	session.runner.step()
	Gestures._key(view, KEY_J)
	await scene.get_tree().process_frame
	for tick in 450:
		session.runner.step()
		if session.world.jobs.size() == 1 and session.world.jobs.values()[0].phase == &"complete":
			break
	if session.world.jobs.size() != 1:
		return "J did not post a job."
	var job: Session.State.JobState = session.world.jobs.values()[0]
	if job.phase != &"complete" or not session.world.character(1).position_xz.is_equal_approx(session.navigation.cell_to_world(job.station)):
		return "Debug worker never reached the site."
	return ""
