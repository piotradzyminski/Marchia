extends RefCounted

const Gestures := preload("res://tests/selection_tests.gd")
const InputTests := preload("res://tests/order_tests.gd")
const SquadPanel := preload("res://scripts/presentation/squad_panel.gd")
const Session := preload("res://scripts/core/game_session.gd")


static func _click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	Gestures._gesture(button.get_viewport(), point, point)


static func panel_creation(scene: Node) -> String:
	var panel: SquadPanel = scene.get_node("HUD/SquadPanel")
	var ui := panel.selection
	var view := scene.get_viewport()
	var session := ui.session
	session.set_physics_process(false)
	session.runner.set_speed(0)
	Gestures._gesture(view, Gestures._feet(ui, 1) - Vector2.ONE * 5, Gestures._feet(ui, 3) + Vector2.ONE * 5)
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	if not panel.primary.is_visible_in_tree():
		return "Missing create button."
	_click(panel.primary)
	if not session.world.squad_ids().is_empty() or session.world.pending_commands.size() != 1:
		return "Creation bypassed pause."
	session.runner.set_speed(1)
	session.runner.step()
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	var group := ui.selected_squad()
	if group == null or group.member_ids.size() != 3:
		return "Creation lost selection."
	_click(panel.actions.get_node("Wall"))
	InputTests.target(ui, Vector2(6, 5))
	await scene.get_tree().physics_frame
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	if group.formation_id != &"" or not panel.hint.text.contains("linię"):
		return "Missing refusal or fallback."
	_click(panel.actions.get_node("Line"))
	Gestures._key(view, KEY_ESCAPE)
	if panel.orders.placing != &"" or not session.world.pending_commands.is_empty():
		return "Cancel changed world."
	session.runner.set_speed(0)
	_click(panel.actions.get_node("Line"))
	InputTests.target(ui, Vector2(6, 5))
	Gestures._key(view, KEY_H)
	await scene.get_tree().physics_frame
	await scene.get_tree().physics_frame
	session.runner.set_speed(1)
	session.runner.step()
	if group.formation_id != &"line" or session.world.character(1).movement_status != &"holding":
		return "Paused orders: %s %s %s %s" % [group.formation_id, session.world.character(1).movement_status, session.world.next_sequence, panel.orders.placing]
	return ""


static func panel_eight(scene: Node) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/squad_eight.tscn") != OK:
		return "Cannot load eight-member scenario."
	await tree.scene_changed
	var panel: SquadPanel = tree.current_scene.get_node("HUD/SquadPanel")
	var ui := panel.selection
	var session: Session = ui.session
	session.set_physics_process(false)
	var runner := session.runner
	var group := ui.selected_squad()
	await tree.process_frame
	await tree.process_frame
	if group == null or group.member_ids.size() != 8:
		return "Missing eight-member selection."
	var choices := {"Line": &"line", "Column": &"column", "Wall": &"shield_wall", "Brace": &"brace"}
	var targets := [Vector2(4, 5), Vector2(5, 6), Vector2(-4, 6), Vector2(5, 6)]
	var index := 0
	for key: String in choices:
		var button: Button = panel.actions.get_node(key)
		_click(button)
		if panel.orders.placing != choices[key]:
			return "Click failed: " + key
		if index == 1:
			Gestures._key(ui.get_viewport(), KEY_R)
			Gestures._key(ui.get_viewport(), KEY_R)
		runner.set_speed(0)
		InputTests.right(ui.get_viewport(), button.get_global_rect().get_center())
		await tree.physics_frame
		await tree.physics_frame
		if not session.world.pending_commands.is_empty() or panel.orders.placing != choices[key]:
			return "Panel leaked input."
		InputTests.target(ui, targets[index])
		await tree.physics_frame
		runner.step()
		if session.world.pending_commands.size() != 1 or group.formation_id == choices[key]:
			return "Incorrect paused formation: " + key
		runner.set_speed(1)
		for tick in 550:
			runner.step()
		if group.formation_id != choices[key] or group.cohesion != 1.0 or group.formation_state != &"formed":
			return "Failed %s: %s %s %s" % [key, group.formation_id, group.cohesion, group.formation_state]
		if index == 1 and not group.facing.is_equal_approx(Vector2.RIGHT):
			return "Rotation failed."
		if index >= 2 and session.formations.active_stance(group.front_ids[0], group.facing, true) != choices[key]:
			return "Not ready: " + key
		index += 1
		await tree.process_frame
		await tree.process_frame
	# Move one member independently, then reselect the squad through its panel.
	session.world_view.sync_positions(session.world, 1.0)
	var member := group.front_ids[0]
	var foot := Gestures._feet(ui, member)
	Gestures._gesture(ui.get_viewport(), foot, foot)
	await tree.process_frame
	await tree.process_frame
	if ui.selected_ids().size() != 1 or not panel.primary.is_visible_in_tree():
		return "Cannot select a single member."
	member = ui.selected_ids()[0]
	var destination := group.slot_assignments[member] + group.facing * 2.5
	InputTests.target(ui, destination)
	await tree.physics_frame
	await tree.physics_frame
	for tick in 160:
		runner.step()
	if session.world.character(member).position_xz.distance_to(group.slot_assignments[member]) < 1:
		return "Member did not leave its slot."
	_click(panel.primary)
	await tree.process_frame
	await tree.process_frame
	if ui.selected_squad() != group:
		return "Cannot reselect squad."
	_click(panel.regroup)
	if session.world.pending_commands.size() != 1 or session.world.pending_commands[0].type != &"form":
		return "Regroup button did not dispatch."
	for tick in 80:
		runner.step()
	if not group.formed or group.cohesion != 1.0:
		return "Regroup failed."
	return ""
