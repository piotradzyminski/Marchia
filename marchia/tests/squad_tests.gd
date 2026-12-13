extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Gestures := preload("res://tests/selection_tests.gd")
const Selection := preload("res://scripts/presentation/selection.gd")


static func membership(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var world := session.world
	var system := session.formations
	var unit := world.character(1)
	var foreign := world.create_character(Vector2.ZERO, 2)
	if system.create_squad(1, []) or system.create_squad(1, [1, 1]) or system.create_squad(1, [1, foreign]):
		return "Invalid squad accepted."
	var first := system.create_squad(1, [1])
	var second := system.create_squad(1, [2])
	if first == 0 or second == 0 or first == second:
		return "Missing unique squad IDs."
	if system.add_members(1, first, [3, 2]) != &"already_assigned" or world.character(3).squad_id != 0:
		return "Partial change or double membership."
	if system.add_members(1, first, [3]) != &"accepted" or system.disband(2, first) == &"accepted":
		return "Squad ownership failed."
	var stock: Dictionary[StringName, int] = {&"shield": 1}
	if session.inventory.initialize_backpack(1, 6, stock) != &"accepted":
		return "Missing backpack."
	var pack := unit.inventory_id
	if world.remove_character(1) or unit.squad_id != first:
		return "Blocked removal altered squad."
	system.remove_member(1, first, 1)
	if world.squad(first).leader_id != 3 or system.add_members(1, second, [1]) != &"accepted":
		return "Leader succession or reassignment failed."
	if world.character(1) != unit or unit.inventory_id != pack or unit.squad_id != second:
		return "Reassignment changed identity or backpack."
	if not world.remove_character(3) or world.squad(first) != null:
		return "Empty squad retained."
	system.disband(1, second)
	if unit.squad_id or world.character(2).squad_id or not world.squad_ids().is_empty():
		return "Disband left dangling links."
	if system.create_squad(1, [1]) <= second:
		return "Squad ID reused."
	session.new_game()
	if not session.world.squad_ids().is_empty() or not session.formations.create_squad(1, [1]):
		return "Stale squad after reset."
	return ""


static func orders(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var runner := session.runner
	var world := session.world
	var squad := session.formations.create_squad(1, [1, 3])
	if runner.submit_squad(2, squad, &"hold") != &"not_owned":
		return "Foreign order accepted."
	if runner.submit_squad(1, squad, &"hold") != &"accepted":
		return "Valid order rejected."
	runner.step()
	for id in [1, 2, 3]:
		if (world.character(id).movement_status == &"holding") != (id != 2):
			return "Wrong squad recipients."
	var results: Array[StringName] = []
	runner.command_processed.connect(func(_seq: int, code: StringName): results.append(code))
	runner.set_speed(0)
	runner.submit_squad(1, squad, &"stop")
	runner.step()
	if not results.is_empty():
		return "Processed while paused."
	session.formations.remove_member(1, squad, 3)
	session.formations.add_members(1, squad, [3])
	runner.set_speed(1)
	runner.step()
	if results != [&"squad_changed"] or world.character(1).movement_status != &"holding":
		return "Stale order applied."
	return ""


static func control_group(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var ui: Selection = scene.get_node("HUD/Selection")
	var view := scene.get_viewport()
	var a := Gestures._feet(ui, 1)
	var b := Gestures._feet(ui, 2)
	var c := Gestures._feet(ui, 3)
	Gestures._gesture(view, a, a)
	Gestures._gesture(view, b, b, true)
	Gestures._key(view, KEY_1, true)
	var id := session.formations.create_squad(1, [1, 3])
	Gestures._gesture(view, c, c)
	Gestures._key(view, KEY_1)
	if ui.selected_ids() != [1, 2] or session.world.squad(id).member_ids != PackedInt64Array([1, 3]):
		return "Control group and squad interfered."
	return ""
