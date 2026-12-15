extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Food := preload("res://tests/food_chain_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const WorkPanel := preload("res://scripts/presentation/character_work_panel.gd")
const City := preload("res://scripts/presentation/city_management_ui.gd")
const Selection := preload("res://scripts/presentation/selection.gd")
const Session := Jobs.Session
const State := Session.State


static func _refresh(scene: Node) -> void:
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame


static func _camera_at(selection: Selection, point: Vector2, zoom: float) -> bool:
	var actual := selection.rig.global_position
	return Vector2(actual.x, actual.z).is_equal_approx(point) and is_equal_approx(selection.rig.camera.size, zoom)


static func _site_center(s: Session, site: State.BuildingState) -> Vector2:
	var center := Vector2.ZERO
	for cell in site.cells:
		center += s.navigation.cell_to_world(cell)
	return center / float(site.cells.size())


static func resident_navigation(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var hut := Food._open(s, &"hut", 9)
	if hut == null:
		return "Cannot create the home fixture."
	Jobs._advance(s, 30)
	var unit := s.world.character(1)
	if unit.home_id != hut.id:
		return "Missing home assignment."
	s.runner.set_speed(0)
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var selection := panel.selection
	var zoom := selection.rig.camera.size
	var tick := s.world.tick
	if not selection.focus_building(hut.id):
		return "Cannot inspect the home."
	await _refresh(scene)
	var resident := panel.find_child("Resident1", true, false) as Button
	if not panel._resident_scroll.is_visible_in_tree() or resident == null \
			or not resident.is_visible_in_tree() or resident.text != unit.display_name() \
			or not panel._details.text.begins_with("Zajęte miejsca: 2/4\n"):
		return "Home did not expose a clickable resident and correct occupancy."
	Buttons._click(resident)
	await _refresh(scene)
	if selection.selected_ids() != [1] or panel._worker != 1 or selection.building_id \
			or panel._resident_scroll.visible or not _camera_at(selection, unit.position_xz, zoom):
		return "Resident click did not select and focus the citizen."
	Buttons._click(panel._unit_tabs.get_child(0) as Button)
	await _refresh(scene)
	if not panel._home_link.is_visible_in_tree() or not panel._home_link.text.contains("Chata I"):
		return "Needs tab is missing its home link."
	Buttons._click(panel._home_link)
	await _refresh(scene)
	if selection.building_id != hut.id or panel._site_id != hut.id or not selection.selected_ids().is_empty() \
			or not _camera_at(selection, _site_center(s, hut), zoom):
		return "Home link did not return to the building and focus the footprint."
	if selection.focus_worker(999999) or selection.focus_building(999999) or selection.building_id != hut.id:
		return "Invalid navigation changed the current selection."
	var second := panel.find_child("Resident2", true, false) as Button
	resident = panel.find_child("Resident1", true, false) as Button
	if resident == null or second == null or not second.is_visible_in_tree() \
			or panel._resident_rows.columns != 2 or not is_equal_approx(resident.position.y, second.position.y) \
			or second.position.x <= resident.position.x:
		return "Residents are not arranged in two columns."
	Buttons._click(second)
	await _refresh(scene)
	if selection.selected_ids() != [2] or panel._worker != 2 or selection.building_id \
			or not _camera_at(selection, s.world.character(2).position_xz, zoom):
		return "Second-column resident did not open the correct character."
	if s.world.tick != tick or not s.world.pending_commands.is_empty() or unit.home_id != hut.id:
		return "Navigation changed simulation state during pause."
	return ""


static func worker_navigation(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var field := Food._open(s, &"field", 9)
	if field == null or s.runner.submit_assignment(1, &"farmer", field.id) != &"accepted":
		return "Cannot create an assigned worker."
	Jobs._advance(s, 12)
	var unit := s.world.character(1)
	if unit.assignment != field.id:
		return "Worker assignment failed."
	s.runner.set_speed(0)
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var selection := panel.selection
	var zoom := selection.rig.camera.size
	var active_job := unit.active_job_id
	var orders := unit.order_queue.duplicate()
	var tick := s.world.tick
	if not selection.focus_building(field.id):
		return "Cannot inspect the workplace."
	await _refresh(scene)
	var worker := panel.find_child("Worker1", true, false) as Button
	if worker == null or not worker.is_visible_in_tree() or not worker.text.contains(unit.character_name):
		return "Workplace did not expose a named worker."
	Buttons._click(worker)
	await _refresh(scene)
	if selection.selected_ids() != [1] or panel._worker != 1 or selection.building_id \
			or not _camera_at(selection, unit.position_xz, zoom):
		return "Worker click did not select and focus the citizen."
	Buttons._click(panel._unit_tabs.get_child(1) as Button)
	await _refresh(scene)
	if not panel._work_link.is_visible_in_tree() or not panel._work_link.text.contains("Pole"):
		return "Profession tab is missing its workplace link."
	Buttons._click(panel._work_link)
	await _refresh(scene)
	if selection.building_id != field.id or panel._site_id != field.id or not selection.selected_ids().is_empty() \
			or not _camera_at(selection, _site_center(s, field), zoom):
		return "Workplace link did not return to the building."
	if unit.assignment != field.id or unit.active_job_id != active_job or unit.order_queue != orders \
			or s.world.tick != tick or not s.world.pending_commands.is_empty():
		return "Navigation interrupted work or submitted a simulation command."
	return ""


static func debug_toggle(scene: Node) -> String:
	var city: City = scene.get_node("HUD/CityManagement")
	var selection := city.selection
	var s := selection.session
	s.set_physics_process(false)
	var hut: State.BuildingState
	for x in range(2, 20):
		if s.buildings.preview(&"hut", Vector2i(x, 4), 0).result == &"accepted":
			hut = Food._open(s, &"hut", x)
			break
	if hut == null:
		return "Cannot create a building for the map overlay."
	s.runner.set_speed(0)
	selection.inspect_worker(1)
	await _refresh(scene)
	var tick := s.world.tick
	var zoom := selection.rig.camera.size
	if not city.debug_checkbox.is_visible_in_tree() or city.debug_checkbox.button_pressed \
			or city.plans.debug_labels_visible() or city.plans.building_caption(hut) != "Chata I":
		return "Normal F5 view shows technical building labels."
	Buttons._click(city.debug_checkbox)
	await _refresh(scene)
	if not city.debug_checkbox.button_pressed or not city.plans.debug_labels_visible() \
			or not city.plans.building_caption(hut).contains("#%d" % hut.id):
		return "DEBUG checkbox did not show the building ID."
	Buttons._click(city.debug_checkbox)
	await _refresh(scene)
	if city.debug_checkbox.button_pressed or city.plans.debug_labels_visible() \
			or city.plans.building_caption(hut) != "Chata I":
		return "DEBUG checkbox did not restore the clean caption."
	if s.world.tick != tick or selection.selected_ids() != [1] or not s.world.pending_commands.is_empty() \
			or not is_equal_approx(selection.rig.camera.size, zoom) or city.window.visible or city.plans.active:
		return "DEBUG checkbox leaked input to the simulation or other HUD controls."
	return ""
