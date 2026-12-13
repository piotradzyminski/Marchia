extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Gestures := preload("res://tests/selection_tests.gd")


static func _setup(scene: Node) -> Session:
	var session: Session = scene.get_node("GameSession")
	session.map_bounds = Rect2i(0, 0, 10, 7)
	session.obstacles.clear()
	session.initial_positions.clear()
	session.starting_depot = Vector2(7.5, 4.5)
	session.starting_planks = 20
	session.new_game()
	return session


static func plan_preview(scene: Node) -> String:
	var session := _setup(scene)
	var system := session.buildings
	var world := session.world
	var nav := session.navigation
	var anchor := Vector2i(4, 3)
	var before := nav.nav_revision
	var doors := [Vector2i(5, 5), Vector2i(2, 4), Vector2i(3, 1), Vector2i(6, 2)]
	for turns in 4:
		var plan := system.preview(&"warehouse", anchor, turns)
		if plan.result != &"accepted" or plan.entrances != [doors[turns]] or plan.cells.size() != 6:
			return "Wrong rotated warehouse layout."
		if plan.capacity != 8 or plan.cells.has(plan.entrances[0]):
			return "Wrong cost or entrance inside footprint."
		plan.cells.clear()
	if not world.buildings.is_empty() or world.inventory_ids().size() != 1 or nav.nav_revision != before or nav.pending_count():
		return "Preview mutated world or navigation."
	if system.preview(&"hut", Vector2i(9, 3), 0).result != &"outside_map":
		return "Partial footprint outside map."
	if system.preview(&"hut", Vector2i(4, 5), 0).result != &"invalid_entrance":
		return "Outside entrance accepted."
	if system.preview(&"hut", world.warehouse_access, 0).result != &"occupied":
		return "Covered starting storage."
	if system.preview(&"bad", anchor, 0).result != &"invalid_plan" or system.preview(&"hut", anchor, 4).result != &"invalid_plan":
		return "Bad type or rotation accepted."
	var tilted := Buildings.new(world, nav, session.inventory, Vector3(1, 1, 0))
	if tilted.preview(&"hut", anchor, 0).result != &"slope":
		return "Accepted non-flat plane."
	if session.inventory.material_capacity({&"plank": -1}) or session.inventory.material_capacity({&"unknown": 2}):
		return "Invalid building cost."
	var obstacle: Array[Vector2i] = [Vector2i(5, 5)]
	nav.set_footprint(-1, obstacle)
	if system.preview(&"hut", anchor, 0).result != &"invalid_entrance":
		return "Door intersects obstacle."
	if system.preview(&"hut", Vector2i(4, 4), 0).result != &"occupied":
		return "Built over terrain obstacle."
	return ""


static func plan_commit(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	var runner := session.runner
	var nav := session.navigation
	var anchor := Vector2i(2, 2)
	var results: Array[StringName] = []
	runner.command_processed.connect(func(_id: int, code: StringName): results.append(code))
	runner.set_speed(0)
	for i in 2:
		if runner.submit_plan(&"hut", anchor, 0) != &"accepted":
			return "Cannot submit paused plan."
	runner.step()
	if not world.buildings.is_empty() or nav.nav_revision != 0 or world.inventory_ids().size() != 1:
		return "Committed during pause."
	runner.set_speed(1)
	runner.step()
	if results != [&"accepted", &"occupied"] or world.buildings.size() != 1 or world.inventory_ids().size() != 2:
		return "Racing plans did not commit exactly once."
	var building: Session.State.BuildingState = world.buildings.values()[0]
	var buffer := world.inventory(building.input_inventory_id)
	if buffer.owner_id != building.id or not buffer.stacks.is_empty() or buffer.capacity != 4:
		return "Missing, prefilled or incorrectly owned buffer."
	if building.stage != &"waiting_materials" or session.inventory.get_available(world.warehouse_id, &"plank") != 20:
		return "Plan spent material or advanced stage."
	if session.inventory.add_stock(buffer.id, &"shield", 1, &"import") != &"category_denied":
		return "Buffer accepted equipment."
	for cell in building.cells:
		if nav.is_walkable(nav.cell_to_world(cell)):
			return "Footprint not blocked."
	if not nav.is_walkable(nav.cell_to_world(building.entrances[0])):
		return "Door not walkable."
	if session.buildings.preview(&"hut", Vector2i(3, 4), 0).result != &"invalid_entrance":
		return "Blocked an existing entrance."
	session.new_game()
	if not session.world.buildings.is_empty() or session.world.inventory_ids().size() != 1:
		return "Plan leaked across reset."
	return ""


static func plan_access(scene: Node) -> String:
	var session := _setup(scene)
	var world := session.world
	var nav := session.navigation
	var system := session.buildings
	var wall: Array[Vector2i] = []
	for y in 7:
		if y not in [2, 3]:
			wall.append(Vector2i(4, y))
	nav.set_footprint(-1, wall)
	var gap := Vector2i(4, 2)
	if system.preview(&"hut", gap, 0).result != &"accepted":
		return "Unobstructed entrance rejected."
	session.runner.submit_plan(&"hut", Vector2i(1, 1), 0)
	session.runner.step()
	if world.buildings.size() != 1 or system.preview(&"hut", gap, 0).result != &"disconnected":
		return "Allowed sealing the only path to an earlier site."
	var cell := Vector2i(7, 1)
	session.runner.submit_plan(&"hut", cell, 0)
	var unit := world.create_character(Vector2(6.9, 1.5))
	session.runner.step()
	if world.buildings.size() != 1 or system.preview(&"hut", cell, 0).result != &"character_present":
		return "Ignored overlapping agent between submission and commit."
	world.character(unit).position_xz = Vector2(7.5, 1.5)
	if session.runner.submit_plan(&"hut", cell, 0) != &"character_present":
		return "Allowed construction under resident."
	return ""


static func plan_shortcuts(scene: Node) -> String:
	var session: Session = scene.get_node("GameSession")
	var overlay: Node2D = scene.get_node("HUD/Plans")
	var legend: Control = overlay.get_node("Legend")
	var view := scene.get_viewport()
	var world := session.world
	if legend.visible or world.warehouse_id != 0:
		return "Test enabled before input."
	Gestures._key(view, KEY_F6)
	await scene.get_tree().process_frame
	var depot := world.warehouse_id
	if not legend.is_visible_in_tree() or not depot or world != session.world:
		return "F6 did not enable planning in main scene."
	Gestures._key(view, KEY_ESCAPE)
	if legend.visible:
		return "Escape failed."
	Gestures._key(view, KEY_B)
	Gestures._key(view, KEY_F6)
	if not legend.visible or world.warehouse_id != depot or session.inventory.ledger_balance(&"plank") != 20:
		return "Repeated shortcut reset the depot or disabled planning."
	var point := view.get_camera_3d().unproject_position(Vector3(5.5, 0, 4.5))
	Gestures._gesture(view, point, point)
	session.runner.step()
	if world.buildings.size() != 1:
		return "Cannot place after F6."
	return ""


static func plan_controls(scene: Node) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/building_plans.tscn") != OK:
		return "Missing planning scene."
	await tree.scene_changed
	var session: Session = tree.current_scene.get_node("GameSession")
	var view := tree.current_scene.get_viewport()
	var camera := view.get_camera_3d()
	session.set_physics_process(false)
	await tree.process_frame
	var legend_point := Vector2(557, 101)
	Gestures._gesture(view, legend_point, legend_point)
	if not session.world.pending_commands.is_empty():
		return "Legend click reached the ground."
	Gestures._key(view, KEY_TAB)
	Gestures._key(view, KEY_R)
	var point := camera.unproject_position(Vector3(5.5, 0, 4.5))
	session.runner.set_speed(0)
	Gestures._gesture(view, point, point)
	await tree.process_frame
	if session.world.pending_commands.size() != 1 or not session.world.buildings.is_empty():
		return "Pending click bypassed simulation."
	session.runner.set_speed(1)
	session.runner.step()
	if session.world.buildings.size() != 1:
		return "Click did not create one plan."
	var site: Session.State.BuildingState = session.world.buildings.values()[0]
	if site.def_id != &"warehouse" or site.rotation != 1 or site.cell != Vector2i(17, 16):
		return "Wrong building, rotation or click projection."
	Gestures._key(view, KEY_ESCAPE)
	Gestures._gesture(view, point, point)
	if not session.world.pending_commands.is_empty():
		return "Escape failed to leave placement mode."
	return ""
