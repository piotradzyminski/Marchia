extends RefCounted

const Gestures := preload("res://tests/selection_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const Jobs := preload("res://tests/job_tests.gd")
const WorkPanel := preload("res://scripts/presentation/work_panel.gd")


static func _click_cell(panel: WorkPanel, cell: Vector2i) -> void:
	var p := panel.session.navigation.cell_to_world(cell)
	var at := panel.selection.rig.camera.unproject_position(Vector3(p.x, 0.06, p.y))
	Gestures._gesture(panel.get_viewport(), at, at)


static func choose(panel: WorkPanel, role: StringName) -> void:
	Buttons._click(panel.find_child("ProfessionPicker", true, false))
	await panel.get_tree().process_frame
	await panel.get_tree().process_frame
	Buttons._click(panel._buttons[role])
	await panel.get_tree().process_frame
	await panel.get_tree().process_frame


static func right_click(panel: WorkPanel, cell: Vector2i) -> void:
	var p := panel.session.navigation.cell_to_world(cell)
	var event := InputEventMouseButton.new()
	event.position = panel.selection.rig.camera.unproject_position(Vector3(p.x, 0.06, p.y))
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = true
	panel.get_viewport().push_input(event, true)
	event.pressed = false
	panel.get_viewport().push_input(event, true)


static func _select(panel: WorkPanel, id: int) -> void:
	var p := Gestures._feet(panel.selection, id) + Vector2.UP * 6
	Gestures._gesture(panel.get_viewport(), p, p)
	await panel.get_tree().process_frame
	await panel.get_tree().process_frame


static func mouse_build(scene: Node) -> String:
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var s := panel.session
	s.set_physics_process(false)
	var tree := scene.get_tree()
	await tree.process_frame
	await tree.process_frame
	var plans := scene.get_node("HUD/Plans")
	Buttons._click(plans._build)
	await tree.process_frame
	await tree.process_frame
	if not plans._catalog.visible:
		return "Menu %s %s" % [plans._build.get_global_rect(), panel.get_viewport_rect()]
	Buttons._click(plans._catalog.get_node("logging_camp"))
	_click_cell(panel, Vector2i(17, 16))
	s.runner.step()
	if plans.active or s.world.buildings.size() != 1:
		return "Placement failed or still capturing clicks."
	var site := s.world.buildings[s.world.buildings.keys().back()]
	await _select(panel, 1)
	if not panel.visible or panel.selection.selected_ids() != [1]:
		return "Missing resident panel."
	await choose(panel, &"woodcutter")
	right_click(panel, site.cell)
	if s.world.pending_commands.size() != 1 or panel.selection.selected_ids() != [1] or panel._error.is_empty():
		return "Invalid workplace changed assignment or selection."
	s.runner.step()
	s.runner.set_speed(0)
	await choose(panel, &"builder")
	right_click(panel, site.cell)
	if s.world.pending_commands.size() != 2 or s.world.character(1).assignment:
		return "Mouse assignment bypassed pause."
	s.runner.set_speed(1)
	Jobs._advance(s, 1500)
	if site.stage != &"operational" or site.recipe_id != &"fell_tree":
		return "Builder did not complete and open the logging camp."
	await choose(panel, &"woodcutter")
	right_click(panel, site.cell)
	Jobs._advance(s, 700)
	if s.runner.jobs.validate_assignment(&"carrier", site.id) != &"accepted":
		return "Camp rejected its own carrier."
	if s.inventory.get_available(site.output_inventory_id, &"wood") != 4:
		return "Woodcutter did not harvest."
	await _select(panel, 2)
	await choose(panel, &"carrier")
	right_click(panel, site.cell)
	Jobs._advance(s, 850)
	if s.inventory.get_available(s.world.warehouse_id, &"wood") < 2:
		return "Carrier did not collect from the logging camp."
	return ""


static func mouse_sawmill(scene: Node) -> String:
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var s := Jobs._setup(scene)
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	Buttons._click(scene.get_node("HUD/Plans")._build)
	s.set_physics_process(false)
	var site := preload("res://tests/production_tests.gd")._factory(s, &"sawmill", 9)
	preload("res://tests/production_tests.gd")._wood(s)
	await _select(panel, 1)
	if not panel.visible:
		return "No selected worker in sawmill test."
	await choose(panel, &"woodcutter")
	s.runner.step()
	if s.world.character(1).profession_id != &"woodcutter":
		return "Button miss %s %s" % [panel.get_global_rect(), panel._buttons[&"woodcutter"].get_global_rect()]
	# The expanded HUD can cover this fixture at the default window aspect.
	# Clicking its background must never issue an assignment.
	var edge := panel.global_position + Vector2(6, 6)
	Gestures._gesture(panel.get_viewport(), edge, edge)
	if not s.world.pending_commands.is_empty() or s.world.character(1).profession_id != &"woodcutter" or panel.selection.selected_ids() != [1]:
		return "Management panel leaked a click."
	var point := s.navigation.cell_to_world(site.cell)
	panel.selection.rig.center_on(Vector3(point.x, 0, point.y))
	right_click(panel, site.cell)
	Jobs._advance(s, 1000)
	if s.world.character(1).profession_id != &"woodcutter" or s.inventory.get_available(site.output_inventory_id, &"plank") != 4:
		return "Sawmill %s %s %s %s %s %s" % [panel._buttons[&"woodcutter"].get_global_rect(), panel.selection.selected_ids(), panel._choice, panel._error, s.world.character(1).profession_id, s.world.character(1).idle_reason]
	right_click(panel, site.cell)
	s.runner.step()
	if s.world.character(1).assignment != site.id:
		return "Right click replaced existing workplace."
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	Buttons._click(panel.find_child("Unassign", true, false))
	s.runner.step()
	if s.world.character(1).profession_id != &"woodcutter" or s.world.character(1).assignment or s.world.assigned_workers.has(site.id):
		return "Mouse unassignment left a stale member."
	return ""
