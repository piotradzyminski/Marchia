extends RefCounted

const Mouse := preload("res://tests/work_panel_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const State := preload("res://scripts/core/world_state.gd")


static func wood_chain(scene: Node) -> String:
	return await _run_chain(scene, false)


static func wood_chain_staggered(scene: Node) -> String:
	return await _run_chain(scene, true)


static func _run_chain(scene: Node, staggered: bool) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/wood_chain.tscn") != OK:
		return "Cannot load wood chain."
	await tree.scene_changed
	var panel: Mouse.WorkPanel = tree.current_scene.get_node("HUD/WorkPanel")
	var s := panel.session
	s.set_physics_process(false)
	var w := s.world
	var sites: Dictionary[StringName, State.BuildingState] = {}
	for site in w.buildings.values():
		sites[site.def_id] = site
	if sites.size() != 3 or not w.stock_ledger.is_empty() or not w.jobs.is_empty() or not w.assigned_workers.is_empty():
		return "Unexpected initial stock or assignments."
	var hut := sites[&"hut"]
	var mill := sites[&"sawmill"]
	var camp := sites[&"logging_camp"]
	var depot := w.warehouse_id
	var forest := w.resource_nodes[w.forest_id]
	var trips: Dictionary[StringName, int] = {}
	s.runner.jobs.logistics.delivered.connect(func(_job: int, dest: int, item: StringName, amount: int):
		var key := StringName("%d/%s" % [dest, item])
		trips[key] = trips.get(key, 0) + amount)
	s.runner.set_speed(1 if staggered else 0)
	var roles := [&"woodcutter", &"craftsman", &"carrier", &"builder"]
	var cells := [camp.cell, mill.cell, w.warehouse_access, hut.cell]
	for i in roles.size():
		await Mouse._select(panel, i + 1)
		await Mouse.choose(panel, roles[i])
		Mouse.right_click(panel, cells[i])
		if w.pending_commands.size() != (2 if staggered else 2 * (i + 1)):
			return "Mouse assignment failed for %s" % roles[i]
		if staggered:
			for step in 155:
				s.runner.step()
			s.world_view.sync_positions(w, 1.0)
	s.runner.set_speed(1)
	var completed := false
	for tick in 6500:
		s.runner.step()
		if tick % 6 == 0 and not Storage._balanced(s):
			return "Unbalanced stock at tick %d" % tick
		if hut.work_done * 4 > trips.get(StringName("%d/plank" % hut.id), 0) * s.buildings.DEFINITIONS[hut.def_id].work_ticks:
			return "Construction before physical plank delivery."
		if hut.stage == &"operational":
			completed = true
		if completed and s.inventory.get_available(depot, &"plank") == 8 and w.reservations.is_empty():
			break
	if not completed or forest.remaining or not w.reservations.is_empty():
		return "Chain stalled: %s trees %d trips %s reservations %s" % [hut.stage, forest.remaining, trips, w.reservations.keys()]
	if trips.get(StringName("%d/wood" % depot)) != 4 or trips.get(StringName("%d/wood" % mill.id)) != 6 \
			or trips.get(StringName("%d/plank" % depot)) != 10 or trips.size() != 4:
		return "Unexpected transfers %s" % str(trips)
	if w.stock_ledger[&"wood"] != {&"production": 6, &"recipe": -6} \
			or w.stock_ledger[&"plank"] != {&"production": 12, &"construction": -4} \
			or s.inventory.get_available(depot, &"plank") != 8 or not Storage._balanced(s):
		return "Incorrect final balances %s" % str(w.stock_ledger)
	return ""
