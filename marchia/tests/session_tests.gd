extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const State := preload("res://scripts/core/world_state.gd")


static func registry(_scene: Node) -> String:
	var state := State.new()
	var first := state.create_character(Vector2.ZERO)
	var second := state.create_character(Vector2.ZERO)
	if first <= 0 or second <= first:
		return "Characters sharing a position need distinct positive IDs."
	if not state.remove_character(second) or state.remove_character(second):
		return "Removal must succeed exactly once."
	var third := state.create_character(Vector2.ONE)
	if third <= second or state.character(second) != null or state.character(first).id != first:
		return "Deleted ID reused or wrong record removed."
	if not state.remove_character(first) or not state.remove_character(third):
		return "Cannot empty registry."
	if state.create_character(Vector2.ZERO) <= third:
		return "Empty registry lost its ID history."
	return ""


static func invalid_data(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var before := session.world.character_ids()
	for bad in [Vector2(NAN, 1), Vector2(0, INF)]:
		if session.create_character(bad) != 0:
			return "Accepted non-finite position."
	for id in [0, -1, 99999]:
		if session.remove_character(id) or session.world.character(id) != null:
			return "Accepted unknown ID."
	if session.world.character_ids() != before or session.world_view.units.get_child_count() != before.size():
		return "Invalid request changed state or views."
	return ""


static func reconstruction(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var view := session.world_view
	var point := Vector2(-4, 6)
	var id := session.create_character(point)
	var old := view.unit_view(id)
	if old == null or old.position != Vector3(-4, 0, 6):
		return "Missing view or incorrect XZ projection."
	old.position = Vector3.ONE
	old.name = "Renamed"
	view.rebuild(session.world)
	if is_instance_valid(old) or session.world.character(id).position_xz != point:
		return "View changed authoritative data or survived rebuild."
	var restored := view.unit_view(id)
	if restored == null or restored.position != Vector3(-4, 0, 6):
		return "Failed to restore view from state."
	if not session.remove_character(id) or is_instance_valid(restored) or view.unit_view(id) != null:
		return "Removed character still has a view."
	if session.create_character(point) <= id:
		return "Session reused a deleted ID."
	return ""


static func reset_session(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var previous := session.world
	var id := session.create_character(Vector2.ZERO)
	var old := session.world_view.unit_view(id)
	session.new_game()
	if previous == session.world or session.world.character(id) != null or is_instance_valid(old):
		return "Previous session leaked into new game."
	if session.world_view.units.get_child_count() != session.initial_positions.size():
		return "Wrong number of views after reset."
	return ""
