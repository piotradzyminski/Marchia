extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const Gestures := preload("res://tests/selection_tests.gd")
const City := preload("res://scripts/presentation/city_management_ui.gd")
const Selection := preload("res://scripts/presentation/selection.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Session := Jobs.Session
const State := Session.State


static func _refresh(scene: Node) -> void:
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame


static func membership(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var selection: Selection = scene.get_node("HUD/Selection")
	if not selection.party_ids().is_empty() or selection.select_party():
		return "New session has marked citizens or an empty party changed selection."
	if s.runner.submit_assignment(1, &"carrier", s.world.warehouse_id) != &"accepted":
		return "Cannot assign the first citizen to a real job."
	Jobs._advance(s, 12)
	var worker := s.world.character(1)
	if worker.assignment != s.world.warehouse_id:
		return "Assignment did not take effect."
	var role := worker.profession_id
	var assignment := worker.assignment
	var job := worker.active_job_id
	var orders := worker.order_queue.duplicate()
	var tick := s.world.tick
	s.runner.set_speed(0)
	var ids: Array[int] = [1, 2]
	for index in 9:
		var id := s.create_character(Vector2(3.5 + index, 9.5))
		if not id:
			return "Cannot create enough citizens to test an unrestricted party."
		ids.append(id)
	var npc := s.create_character(Vector2(3.5, 10.5), 2)
	if not npc or selection.set_party_member(npc, true) or selection.set_party_member(999999, true):
		return "NPC or nonexistent citizen admitted."
	for id in ids:
		if not selection.set_party_member(id, true):
			return "Valid citizen not admitted; possible size limit."
	if selection.party_ids().size() != 11 or selection.set_party_member(1, true):
		return "Party was capped or duplicate membership was accepted."
	var copy := selection.party_ids()
	copy.clear()
	if selection.party_ids() != ids or not selection.select_party() or selection.selected_ids() != ids:
		return "Party is not a stable list or select-all omitted a citizen."
	if not selection.set_party_member(1, false) or selection.set_party_member(1, false) \
			or not selection.set_party_member(1, true):
		return "Unmarking or remarking failed."
	if worker.profession_id != role or worker.assignment != assignment or worker.active_job_id != job \
			or worker.order_queue != orders or worker.squad_id or not s.world.squad_ids().is_empty() \
			or s.world.tick != tick or not s.world.pending_commands.is_empty() or not Storage._balanced(s):
		return "Membership or selection changed simulation state."
	var dead := int(ids.back())
	if s.characters.damage(dead, s.world.character(dead).health) <= 0 or selection.party_ids().has(dead) \
			or selection.set_party_member(dead, true):
		return "Dead citizen remained in the party or could be re-added."
	await _refresh(scene)
	if selection._party_ids.has(dead) or selection.selected_ids().has(dead):
		return "Death was not pruned while the party window was closed."
	var deleted := ids[ids.size() - 2]
	if not s.remove_character(deleted) or selection.party_ids().has(deleted):
		return "Removed citizen remained in the party."
	await _refresh(scene)
	if selection._party_ids.has(deleted):
		return "Deleted citizen was not pruned."
	s.new_game()
	if not selection.party_ids().is_empty() or not selection.selected_ids().is_empty():
		return "Party survived a new game with reused IDs."
	return ""


static func _click_cell(city: City, item: TreeItem, column: int, checkbox := false) -> void:
	var rect := city.table.get_item_area_rect(item, column)
	var local := rect.get_center()
	if checkbox:
		# The check icon is at the left of the editable cell.
		local.x = rect.position.x + minf(10.0, rect.size.x * 0.5)
	var point := city.table.get_global_transform() * local
	Gestures._gesture(city.get_viewport(), point, point)


static func panel(scene: Node) -> String:
	var city: City = scene.get_node("HUD/CityManagement")
	var selection := city.selection
	var s := selection.session
	s.set_physics_process(false)
	s.runner.set_speed(0)
	var tick := s.world.tick
	var zoom := selection.rig.camera.size
	await _refresh(scene)
	Buttons._click(city.menu_buttons[&"party"])
	await _refresh(scene)
	if not city.window.visible or city.mode != &"party" or not city.party_tabs.is_visible_in_tree() \
			or city.table.get_root().get_child_count() != 0 or not city.select_party_button.disabled:
		return "Empty party screen did not open."
	Buttons._click(city.party_tabs.get_child(1) as Button)
	await _refresh(scene)
	var first := city.table.get_root().get_first_child()
	if city.party_tab != 1 or first == null or city.table.get_root().get_child_count() != s.world.character_ids().size() \
			or city.table.columns != 6 or not first.is_editable(City.PARTY_CHECK_COLUMN):
		return "Citizen tab or membership column missing."
	var id := int(first.get_metadata(0))
	var unit := s.world.character(id)
	if first.get_text(0) != unit.display_name() or first.get_text(1) != "%d/%d" % [unit.health, unit.max_health()] \
			or first.get_text(2).is_empty() or first.get_text(3).is_empty() or first.get_text(4).is_empty():
		return "Citizen readout is incomplete."
	_click_cell(city, first, City.PARTY_CHECK_COLUMN, true)
	await _refresh(scene)
	if selection.party_ids() != [id] or not city.window.visible or city.select_party_button.disabled:
		return "Membership checkbox did not add the citizen or closed the menu."
	Buttons._click(city.party_tabs.get_child(0) as Button)
	await _refresh(scene)
	first = city.table.get_root().get_first_child()
	if city.table.get_root().get_child_count() != 1 or first == null or not first.is_checked(City.PARTY_CHECK_COLUMN):
		return "Party tab did not preserve the checked citizen."
	_click_cell(city, first, 0)
	await _refresh(scene)
	var camera := selection.rig.global_position
	if city.window.visible or selection.selected_ids() != [id] \
			or not Vector2(camera.x, camera.z).is_equal_approx(unit.position_xz):
		return "Name click did not focus the citizen."
	Buttons._click(city.menu_buttons[&"party"])
	await _refresh(scene)
	if city.table.get_root().get_child_count() != 1:
		return "Closing the menu discarded membership."
	first = city.table.get_root().get_first_child()
	_click_cell(city, first, City.PARTY_CHECK_COLUMN, true)
	await _refresh(scene)
	if not selection.party_ids().is_empty() or city.table.get_root().get_child_count() != 0:
		return "Unchecking did not remove the citizen."
	if not selection.set_party_member(id, true) or not selection.set_party_member(2, true):
		return "Cannot prepare two marked citizens."
	city._refresh(true)
	await _refresh(scene)
	Buttons._click(city.select_party_button)
	await _refresh(scene)
	if city.window.visible or selection.selected_ids() != [id, 2] or selection.party_ids() != [id, 2]:
		return "Select party did not select the whole list."
	if s.world.tick != tick or not s.world.pending_commands.is_empty() or city.plans.active \
			or not s.world.squad_ids().is_empty() or not is_equal_approx(selection.rig.camera.size, zoom):
		return "Party controls leaked to the simulation or camera zoom."
	return ""
