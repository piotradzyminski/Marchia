extends RefCounted


# An empty string indicates success. Each check receives a fresh main scene.
static func sandbox(scene: Node) -> String:
	const Mouse := preload("res://tests/work_panel_tests.gd")
	const Buttons := preload("res://tests/squad_panel_tests.gd")
	var s: GameSession = scene.get_node("GameSession")
	s.set_physics_process(false)
	var w := s.world
	var plans := scene.get_node("HUD/Plans")
	var bar := scene.get_node("HUD/SettlementBar")
	var panel: Mouse.WorkPanel = scene.get_node("HUD/WorkPanel")
	var tree := scene.get_tree()
	await tree.process_frame
	await tree.process_frame
	if w.character_ids().size() != 20 or not w.assigned_workers.is_empty() or not w.buildings.is_empty() \
			or s.inventory.get_available(w.warehouse_id, &"plank") != 100 or w.resource_nodes[w.forest_id].remaining != 64:
		return "Incorrect sandbox starting stock or residents."
	var bounds := s.ground.global_transform * s.ground.get_aabb()
	var collision := s.ground.get_node("Surface/CollisionShape3D") as CollisionShape3D
	if s.map_bounds.get_area() != 2 * 24 * 24 or bounds.size != Vector3(36, 0.4, 32) or collision.shape.size != bounds.size:
		return "Sandbox terrain, collision and navigation dimensions differ."
	if not s.obstacles.is_empty() or not s.navigation.is_walkable(Vector2(-3, -1)) or not s.navigation.is_walkable(Vector2(17.5, 15.5)):
		return "Sandbox has obsolete obstacles or inaccessible extension."
	for rock in ["TallRock", "LowRock", "SmallRock"]:
		var obstacle := scene.get_node_or_null("WorldView/Terrain/" + rock) as MeshInstance3D
		if obstacle != null and obstacle.mesh != null and obstacle.is_visible_in_tree():
			return "Sandbox still renders " + rock
	var women := 0
	for id in w.character_ids():
		var unit := w.character(id)
		women += int(unit.is_female)
		if unit.profession_id or not s.navigation.is_walkable(unit.position_xz, 0.3):
			return "Invalid spawn %d" % id
	if women != 5:
		return "Expected five women in sandbox."
	if s.navigation.is_walkable(s.navigation.cell_to_world(s.forest_cells.position)) or plans.active:
		return "Forest or build mode incorrect."
	Buttons._click(bar._speeds[0])
	const CityUI := preload("res://scripts/presentation/city_management_ui.gd")
	var city: CityUI = scene.get_node("HUD/CityManagement")
	Buttons._click(city.menu_buttons[&"build"])
	await tree.process_frame
	await tree.process_frame
	var seen := {}
	var group := city.table.get_root().get_first_child()
	while group != null:
		if not group.collapsed or group.get_metadata(0) != null:
			return "Building categories must start collapsed and not represent plans."
		var item := group.get_first_child()
		while item != null:
			var kind: StringName = item.get_metadata(0)
			seen[kind] = true
			if kind == &"logging_camp":
				group.collapsed = false
				item.select(0)
			item = item.get_next()
		group = group.get_next()
	for kind in s.buildings.DEFINITIONS:
		if not seen.has(kind):
			return "Missing building " + kind
	city._update_build_button()
	Buttons._click(city.build_button)
	await tree.process_frame
	await tree.process_frame
	Buttons._click(plans._rotate_button)
	if plans.turns != 1:
		return "Rotate click failed."
	Mouse._click_cell(panel, Vector2i(12, 12))
	s.runner.step()
	if s.runner.speed() != 0 or w.pending_commands.size() != 1 or not w.buildings.is_empty():
		return "Active pause failed to queue plan."
	for speed in [4, 2, 1]:
		Buttons._click(bar._speeds[speed])
		if s.runner.speed() != speed:
			return "Speed button failed."
	s.runner.step()
	if w.buildings.size() != 1:
		return "Queued building did not appear."
	await Mouse._select(panel, 1)
	await Mouse.choose(panel, &"builder")
	Mouse.right_click(panel, Vector2i(12, 12))
	for tick in 2400:
		s.runner.step()
	var camp: GameSession.State.BuildingState = w.buildings.values()[0]
	if camp.stage != &"operational" or camp.resource_id != w.forest_id:
		return "Sandbox construction or forest link failed."
	await Mouse.choose(panel, &"woodcutter")
	Mouse.right_click(panel, camp.cell)
	for tick in 500:
		s.runner.step()
	await tree.process_frame
	await tree.process_frame
	if w.resource_nodes[w.forest_id].remaining != 63 or bar._labels[&"trees"].text != "63":
		return "Forest counter did not update."
	return ""


static func camera(scene: Node) -> String:
	var active := scene.get_viewport().get_camera_3d()
	if active == null or active.projection != Camera3D.PROJECTION_ORTHOGONAL:
		return "Expected an active orthographic camera."
	return ""


static func ground(scene: Node) -> String:
	var mesh := scene.get_node_or_null("WorldView/Terrain/Ground") as MeshInstance3D
	if mesh == null or mesh.mesh == null or not mesh.is_visible_in_tree():
		return "Missing or hidden ground mesh."
	var active := scene.get_viewport().get_camera_3d()
	if active == null or not active.is_position_in_frustum(mesh.global_position):
		return "The ground center is outside the camera view."
	return ""


static func sun(scene: Node) -> String:
	var light := scene.get_node_or_null("WorldView/DirectionalLight3D") as DirectionalLight3D
	if light == null or not light.is_visible_in_tree() or light.light_energy <= 0.0:
		return "Missing or inactive directional light."
	return ""
