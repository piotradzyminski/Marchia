extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Food := preload("res://tests/food_chain_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const WorkPanel := preload("res://scripts/presentation/character_work_panel.gd")
const Session := Jobs.Session
const State := Session.State
const Entry := Session.Inventory.Entry


static func _setup(scene: Node) -> Session:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	return s


static func _housed(s: Session, home: int) -> int:
	var count := 0
	for id in s.world.character_ids():
		var unit := s.world.character(id)
		if unit.alive and unit.home_id == home:
			count += 1
	return count


static func _wait_rest(s: Session, job: State.JobState) -> bool:
	if job == null or job.kind != &"rest":
		return false
	for tick in 3000:
		s.runner.step()
		if job.phase == &"complete":
			return true
		if job.phase == &"cancelled":
			return false
	return false


static func _resident_grid_matches(panel: WorkPanel, count: int) -> bool:
	var grid := panel._resident_rows
	if grid.columns != 2 or grid.get_child_count() != count or not panel._resident_scroll.is_visible_in_tree():
		return false
	var previous_y := -1.0
	for index in range(0, count, 2):
		var left := grid.get_child(index) as Button
		var right := grid.get_child(index + 1) as Button
		if left == null or right == null or left.position.y <= previous_y \
				or not is_equal_approx(left.position.y, right.position.y) or right.position.x <= left.position.x:
			return false
		previous_y = left.position.y
	return true


static func upgrade_capacity(scene: Node) -> String:
	var s := _setup(scene)
	var hut := Food._open(s, &"hut", 9)
	if hut == null:
		return "Cannot create a hut."
	var pantry_id := hut.input_inventory_id
	var pantry := s.world.inventory(pantry_id)
	if s.inventory.add_stock(pantry_id, &"bread", 3, &"import") != &"accepted" \
			or s.inventory.add_stock(pantry_id, &"water", 2, &"import") != &"accepted":
		return "Cannot fill the original pantry."
	for index in 5:
		if not s.create_character(Vector2(3.5 + index, 9.5)):
			return "Cannot create extra residents."
	Jobs._advance(s, 30)
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	panel.selection.building_id = hut.id
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	if _housed(s, hut.id) != 4 or pantry.capacity != 16 or hut.input_targets != {&"bread": 8, &"water": 8} \
			or not panel._details.text.begins_with("Zajęte miejsca: 4/4\n"):
		return "Hut I capacity or resident count is wrong."
	if not _resident_grid_matches(panel, 4):
		return "Hut I residents must occupy two columns and two rows."
	if s.runner.submit_upgrade(hut.id) != &"accepted":
		return "Cannot order a real hut upgrade."
	s.runner.step()
	if hut.saved_input != pantry_id or hut.level != 1 or hut.input_inventory_id == pantry_id:
		return "Upgrade did not protect the original pantry."
	if s.inventory.add_stock(hut.input_inventory_id, &"plank", 4, &"import") != &"accepted" \
			or s.runner.submit_assignment(1, &"builder", hut.id) != &"accepted":
		return "Cannot supply or staff the upgrade."
	for tick in 1000:
		s.runner.step()
		if hut.level == 2 and hut.stage == &"operational":
			break
	Jobs._advance(s, 30)
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	if hut.level != 2 or hut.stage != &"operational" or hut.input_inventory_id != pantry_id \
			or hut.saved_input != 0 or _housed(s, hut.id) != 6:
		return "Upgrade failed to restore the pantry or house exactly six residents."
	if pantry.capacity != 24 or pantry.item_limits != {&"bread": 12, &"water": 12} \
			or hut.input_targets != {&"bread": 12, &"water": 12} \
			or pantry.stacks != {&"bread": 3, &"water": 2}:
		return "Upgraded pantry lost stock or has incorrect limits."
	if not panel._details.text.begins_with("Zajęte miejsca: 6/6\n") \
			or not panel._details.text.contains("Chleb: 3/12") or not panel._details.text.contains("Woda: 2/12"):
		return "Hut II HUD counted stock rows as residents or used old limits."
	if not _resident_grid_matches(panel, 6):
		return "Hut II residents must occupy two columns and three rows."
	return "" if Storage._balanced(s) else "Upgrade broke stock accounting."


static func combined_rest(scene: Node) -> String:
	var s := _setup(scene)
	var hut := Food._open(s, &"hut", 9)
	if hut == null:
		return "Cannot create a home."
	var pantry := hut.input_inventory_id
	for item: StringName in [&"bread", &"water"]:
		if s.inventory.add_stock(pantry, item, 1, &"import") != &"accepted":
			return "Cannot prepare provisions."
	# A full backpack cannot block eating or drinking at the resident's own home.
	if s.inventory.initialize_backpack(1, 1, {&"plank": 1}) != &"accepted":
		return "Cannot prepare full backpack."
	Jobs._advance(s, 30)
	var unit := s.world.character(1)
	if unit.home_id != hut.id:
		return "Resident is not housed."
	unit.food_minutes = 0
	unit.thirst_minutes = 0
	unit.awake_left = 0
	Jobs._advance(s, 6)
	var task: State.JobState = s.world.jobs.get(unit.active_job_id)
	if task == null or task.kind != &"rest" or task.destination_id != hut.id \
			or s.inventory.get_available(pantry, &"bread") != 1 or s.inventory.get_available(pantry, &"water") != 1:
		return "Combined home visit was not planned or consumed supplies remotely."
	if not _wait_rest(s, task):
		return "Combined rest did not complete."
	if unit.food_minutes != State.RESIDENT.meal_minutes or unit.thirst_minutes != State.RESIDENT.drink_minutes \
			or unit.awake_left != State.RESIDENT.awake_minutes or unit.active_job_id != 0:
		return "One completed rest did not satisfy all three needs."
	if s.inventory.ledger_balance(&"bread") or s.inventory.ledger_balance(&"water") \
			or s.world.inventory(unit.inventory_id).stacks != {&"plank": 1}:
		return "Rest duplicated provisions or changed the backpack cargo."
	return "" if Storage._balanced(s) else "Combined rest broke stock accounting."


static func personal_and_reserved(scene: Node) -> String:
	var s := _setup(scene)
	var hut := Food._open(s, &"hut", 9)
	if hut == null:
		return "Cannot create a home."
	var pantry := hut.input_inventory_id
	if s.inventory.add_stock(pantry, &"bread", 1, &"import") != &"accepted" \
			or s.inventory.add_stock(pantry, &"water", 1, &"import") != &"accepted" \
			or s.inventory.initialize_backpack(1, 5, {&"bread": 1}) != &"accepted":
		return "Cannot prepare rest priority fixture."
	var reservation := s.world._allocate_id()
	if s.inventory.reserve_bundle(reservation, [Entry.new(pantry, &"water", 1)], []) != &"accepted":
		return "Cannot reserve pantry water."
	Jobs._advance(s, 30)
	var unit := s.world.character(1)
	# Positive needs, but under the provisional 50% top-up threshold.
	unit.food_minutes = 300
	unit.thirst_minutes = 300
	unit.awake_left = 0
	Jobs._advance(s, 6)
	if not _wait_rest(s, s.world.jobs.get(unit.active_job_id)):
		return "Reserved water prevented sleep."
	if unit.food_minutes != State.RESIDENT.meal_minutes or unit.awake_left != State.RESIDENT.awake_minutes \
			or unit.thirst_minutes >= 300 or unit.thirst_minutes <= 0:
		return "Proactive food refill or reserved-water exclusion failed."
	if s.inventory.get_available(unit.inventory_id, &"bread") != 0 \
			or s.inventory.get_available(pantry, &"bread") != 1 \
			or s.world.inventory(pantry).stacks.get(&"water", 0) != 1 \
			or s.inventory.get_available(pantry, &"water") != 0:
		return "Own backpack priority or reservation integrity failed."
	s.inventory.release_reservations(reservation)
	return "" if Storage._balanced(s) else "Personal rest broke stock accounting."


static func empty_home_rest(scene: Node) -> String:
	var s := _setup(scene)
	var home := Food._open(s, &"hut", 9)
	var other := Food._open(s, &"hut", 14)
	if home == null or other == null:
		return "Cannot create two homes."
	for item: StringName in [&"bread", &"water"]:
		if s.inventory.add_stock(other.input_inventory_id, item, 1, &"import") != &"accepted":
			return "Cannot supply the other home."
	Jobs._advance(s, 30)
	var unit := s.world.character(1)
	if unit.home_id != home.id:
		return "Wrong home for privacy test."
	unit.food_minutes = 0
	unit.thirst_minutes = 0
	unit.awake_left = 0
	Jobs._advance(s, 6)
	if not _wait_rest(s, s.world.jobs.get(unit.active_job_id)):
		return "Empty pantry prevented sleep."
	if unit.awake_left != State.RESIDENT.awake_minutes or unit.food_minutes != 0 or unit.thirst_minutes != 0 \
			or s.inventory.get_available(other.input_inventory_id, &"bread") != 1 \
			or s.inventory.get_available(other.input_inventory_id, &"water") != 1:
		return "Sleep created food/water or consumed another household's private supplies."
	return "" if Storage._balanced(s) else "Rest in empty home broke stock accounting."


static func public_water_priority(scene: Node) -> String:
	var s := _setup(scene)
	var well := Food._open(s, &"well", 4)
	var warehouse := Food._open(s, &"warehouse", 14)
	if well == null or warehouse == null:
		return "Cannot create water source fixtures."
	if s.inventory.add_stock(well.output_inventory_id, &"water", 1, &"production") != &"accepted" \
			or s.inventory.add_stock(warehouse.input_inventory_id, &"water", 1, &"import") != &"accepted":
		return "Cannot supply both water sources."
	var unit := s.world.character(1)
	unit.thirst_minutes = 0
	Jobs._advance(s, 6)
	var task: State.JobState = s.world.jobs.get(unit.active_job_id)
	if task == null or task.kind != &"meal" or task.item_id != &"water" \
			or task.source_id != warehouse.input_inventory_id:
		return "A nearby well overrode available water in public storage."
	for tick in 1200:
		s.runner.step()
		if task.phase == &"complete":
			break
	if task.phase != &"complete" or unit.thirst_minutes != State.RESIDENT.drink_minutes \
			or s.inventory.get_available(well.output_inventory_id, &"water") != 1 \
			or s.inventory.get_available(warehouse.input_inventory_id, &"water") != 0:
		return "Chosen public water source was not consumed exactly once."
	return "" if Storage._balanced(s) else "Public drinking broke stock accounting."
