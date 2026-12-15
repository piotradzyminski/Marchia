extends RefCounted

const SessionState := preload("res://scripts/core/world_state.gd")
const Mouse := preload("res://tests/work_panel_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const Gestures := preload("res://tests/selection_tests.gd")
const Jobs := preload("res://tests/job_tests.gd")
const Management := preload("res://scripts/presentation/work_panel.gd")


static func _refresh(panel: Management) -> void:
	for i in 3:
		await panel.get_tree().process_frame


static func profession_group(scene: Node) -> String:
	var p: Management = scene.get_node("HUD/WorkPanel")
	var s := p.session
	s.set_physics_process(false)
	var outside := s.create_character(Vector2(100, 100))
	for id in [1, 2, outside]:
		s.runner.submit_assignment(id, &"carrier")
	s.runner.step()
	await Mouse._select(p, 2)
	var event := InputEventMouseButton.new()
	event.position = Gestures._feet(p.selection, 2) + Vector2.UP * 6
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.double_click = true
	p.get_viewport().push_input(event, true)
	Gestures._button(p.get_viewport(), event.position, false)
	await _refresh(p)
	if p.selection.selected_ids() != [1, 2] or p._worker != 2:
		return "Double click did not isolate the visible profession."
	s.runner.set_speed(0)
	await Mouse.choose(p, &"farmer")
	if s.world.pending_commands.size() != 2 or s.world.character(1).profession_id != &"carrier":
		return "Group profession bypassed pause."
	s.runner.set_speed(1)
	s.runner.step()
	for id in [1, 2]:
		if s.world.character(id).profession_id != &"farmer":
			return "Group profession did not apply to both residents."
	if s.world.character(outside).profession_id != &"carrier" or s.world.character(3).profession_id:
		return "Profession change leaked outside selection."
	s.enable_building_test()
	s.runner.set_speed(0)
	s.runner.submit_assignment(1, &"carrier", s.world.warehouse_id)
	await Mouse.choose(p, &"baker")
	s.runner.set_speed(1)
	s.runner.step()
	if not s.world.warehouse_id or s.world.character(1).assignment != s.world.warehouse_id or s.world.character(2).profession_id != &"baker":
		return "Group change overwrote a queued employment."

	return ""


static func group_details(scene: Node) -> String:
	var p: Management = scene.get_node("HUD/WorkPanel")
	var s := p.session
	s.set_physics_process(false)
	await Mouse._select(p, 1)
	var at := Gestures._feet(p.selection, 2)
	Gestures._gesture(p.get_viewport(), at, at, true)
	await _refresh(p)
	if p._portraits.get_child_count() != 2 or p._worker != 1:
		return "Missing portraits."
	Buttons._click(p._pack_tabs.get_child(1))
	Buttons._click(p._unit_tabs.get_child(3))
	Buttons._click(p._portraits.get_child(1))
	await _refresh(p)
	if p.selection.selected_ids() != [1,2] or p._worker != 2 or p._pack_tab != 1 or p._unit_tab != 3 \
			or not p._details.text.contains("Mieszkaniec 2") or not p._inventory.text.contains("Trzymany"):
		return "Switching portraits lost group or tab state."
	Buttons._click(p._pack_tabs.get_child(0))
	await _refresh(p)
	if not p._inventory.text.contains("Nogi") or not p._inventory.text.contains("Głowa") or p._unit_tab != 3:
		return "Slots and details not independent."
	Gestures._gesture(p.get_viewport(), Vector2.ONE, Vector2.ONE)
	await _refresh(p)
	if p.visible or not s.world.pending_commands.is_empty():
		return "UI leaked input or did not close."
	return ""


static func building_management(scene: Node) -> String:
	var tree := scene.get_tree()
	if tree.change_scene_to_file("res://scenes/debug/wood_chain.tscn") != OK:
		return "Cannot load scene."
	await tree.scene_changed
	var p: Management = tree.current_scene.get_node("HUD/WorkPanel")
	var s := p.session
	s.set_physics_process(false)
	var w := s.world
	var sites := {}
	for site in w.buildings.values():
		sites[site.def_id] = site
	var camp: SessionState.BuildingState = sites[&"logging_camp"]
	var mill: SessionState.BuildingState = sites[&"sawmill"]
	Mouse._click_cell(p, camp.cell)
	await _refresh(p)
	if p._site_id != camp.id or p._site_tabs.get_child(0).visible or not p._site_tabs.get_child(2).visible:
		return "Invalid building tabs."
	s.runner.set_speed(0)
	var hire := p.find_child("Hire_woodcutter", true, false) as Button
	if hire == null:
		return "No hiring button."
	Buttons._click(hire)
	await Mouse._select(p, 1)
	if w.pending_commands.size() != 1 or w.character(1).assignment or p._site_id != camp.id:
		return "Hiring bypassed pause or closed building."
	s.runner.set_speed(1)
	Jobs._advance(s, 220)
	Buttons._click(p._site_tabs.get_child(2))
	await _refresh(p)
	if p._site_tab != 2 or not p._details.text.contains("Drewno") or not p._details.text.contains("%"):
		return "No live production details."
	if s.runner.submit_production(camp.id, false, 3) == &"accepted" or s.runner.submit_production(w.warehouse_id, true, 0) == &"accepted":
		return "Invalid production settings accepted."
	var cycle := w.jobs[camp.cycle_id]
	var progress := cycle.progress
	s.runner.set_speed(0)
	Buttons._click(p._pause_cycle)
	Buttons._click(p._priorities.get_child(3))
	if camp.production_paused or camp.priority != 0 or w.pending_commands.size() != 2:
		return "Production settings bypassed pause."
	s.runner.set_speed(1)
	Jobs._advance(s, 420)
	await _refresh(p)
	if not camp.production_paused or camp.priority != 2 or cycle.progress != progress or not w.reservations.has(cycle.id):
		return "Paused production lost progress, reservation or priority."
	Buttons._click(p._pause_cycle)
	Jobs._advance(s, 6)
	if camp.production_paused or cycle.progress > progress + 6 or camp.cycle_id != cycle.id:
		return "Production caught up on paused ticks."
	Mouse._click_cell(p, mill.cell)
	await _refresh(p)
	if p._site_tab != 2 or p._site_id != mill.id or not p._details.text.contains("Deski"):
		return "Switching sites lost production tab."
	s.runner.set_speed(0)
	Buttons._click(p._target_buttons.get_child(3))
	Buttons._click(p._target_buttons.get_child(3))
	await _refresh(p)
	if mill.stock_target or p._shown_target != 20:
		return "Target clicks did not accumulate during pause."
	s.runner.set_speed(1)
	Jobs._advance(s, 1)
	if mill.stock_target != 20 or camp.stock_target:
		return "Stock target applied to wrong site."
	Buttons._click(p._target_buttons.get_child(4))
	Jobs._advance(s, 1)
	if mill.stock_target:
		return "Continuous production was not restored."
	Jobs._advance(s, 450)
	Mouse._click_cell(p, camp.cell)
	await _refresh(p)
	if not p._inventory.text.contains("Drewno   × 2"):
		return "Output not visible."
	Mouse._click_cell(p, w.warehouse_access)
	await _refresh(p)
	if p._inventory.text.contains("Drewno") or p._site_tab != 1 or p._site_tabs.get_child(2).visible:
		return "Global stock or wrong depot tabs."
	Mouse._click_cell(p, camp.cell)
	await _refresh(p)
	var inspect := p.find_child("Worker1", true, false) as Button
	if inspect == null:
		return "Staff list missing."
	Buttons._click(inspect)
	await _refresh(p)
	if p._worker != 1 or p._site_id or p.selection.selected_ids() != [1]:
		return "Staff entry did not open worker."
	Mouse._click_cell(p, camp.cell)
	await _refresh(p)
	if p._site_id != camp.id or not w.pending_commands.is_empty():
		return "Inspecting site changed the selected worker assignment."
	Buttons._click(p.find_child("Remove1", true, false))
	s.runner.step()
	if w.character(1).assignment:
		return "Staff removal failed."
	var hut: SessionState.BuildingState = sites[&"hut"]
	Mouse._click_cell(p, hut.cell)
	await _refresh(p)
	if p._site_tabs.get_child(0).visible:
		return "Unfinished hut showed residents."
	s.runner.submit_cancel_building(hut.id)
	s.runner.step()
	await _refresh(p)
	if p.visible or p.selection.building_id:
		return "Stale building selection."
	return ""


static func home_management(scene: Node) -> String:
	var p: Management = scene.get_node("HUD/WorkPanel")
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	await _refresh(p)
	Buttons._click(scene.get_node("HUD/Plans")._build)
	var hut := s.world.buildings[Jobs._site(s, 9)]
	Mouse._click_cell(p, hut.cell)
	await _refresh(p)
	if p._site_id != hut.id or p._site_tab != 1:
		return "Cannot inspect active construction."
	s.runner.submit_assignment(1, &"builder", hut.id)
	Jobs._advance(s, 1300)
	await _refresh(p)
	if hut.stage != &"operational" or p._site_tab or not p._site_tabs.get_child(0).is_visible_in_tree() \
			or p._site_tabs.get_child(1).visible or p._site_tabs.get_child(2).visible:
		return "Completed home did not switch to residents."
	return ""


static func cargo_details(scene: Node) -> String:
	var p: Management = scene.get_node("HUD/WorkPanel")
	const logistics := preload("res://tests/logistics_tests.gd")
	var s := logistics._setup(scene)
	s.set_physics_process(false)
	await _refresh(p)
	Buttons._click(scene.get_node("HUD/Plans")._build)
	var job := logistics._loaded(s)
	if job == null:
		return "Missing cargo."
	await Mouse._select(p, 1)
	Buttons._click(p._pack_tabs.get_child(1))
	await _refresh(p)
	if p._inventory.text.count("Deski") != 1 or not p._inventory.text.contains("Pusto") or not p._inventory.text.contains("× 4"):
		return "Carried materials counted twice."
	Jobs._advance(s, 600)
	await _refresh(p)
	if p._inventory.text.contains("Deski"):
		return "Delivered cargo still shown."
	return ""


static func upgrade_button(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var p: Management = scene.get_node("HUD/WorkPanel")
	var hut := preload("res://tests/food_chain_tests.gd")._open(s, &"hut", 9)
	await _refresh(p)
	Mouse._click_cell(p, hut.cell)
	await _refresh(p)
	if not p._upgrade.is_visible_in_tree():
		return "Missing upgrade button."
	s.runner.set_speed(0)
	Buttons._click(p._upgrade)
	if hut.stage != &"operational" or s.world.pending_commands.size() != 1:
		return "Upgrade bypassed pause."
	s.runner.set_speed(1)
	s.runner.step()
	if s.runner.submit_upgrade(hut.id) == &"accepted":
		return "Duplicate upgrade accepted."
	s.runner.submit_assignment(1, &"builder", hut.id)
	for tick in 1000:
		s.runner.step()
		if hut.work_done:
			break
	if not hut.work_done:
		return "No partial upgrade."
	s.runner.submit_cancel_building(hut.id)
	s.runner.step()
	if hut.level != 1 or hut.stage != &"operational" or not s.world.buildings.has(hut.id) or s.world.salvage_sites.is_empty():
		return "Cancelled upgrade destroyed original hut."
	s.runner.submit_upgrade(hut.id)
	Jobs._advance(s, 1600)
	await _refresh(p)
	if hut.level != 2 or p._upgrade.visible or not p._site_card.text.contains("Chata II") or s.runner.submit_upgrade(hut.id) == &"accepted":
		return "Hut did not reach tier II."
	return ""


static func women_group(scene: Node) -> String:
	var p: Management = scene.get_node("HUD/WorkPanel")
	var s := p.session
	s.set_physics_process(false)
	for id in [1, 2]:
		s.world.character(id).is_female = true
	if s.runner.submit_assignment(1, &"builder") != &"invalid_profession":
		return "Unavailable profession accepted."
	for role: StringName in [&"", &"carrier", &"farmer", &"baker"]:
		for id in [1, 2, 3]:
			if s.runner.submit_assignment(id, role) != &"accepted":
				return "Allowed profession rejected."
		s.runner.step()
		await Mouse._select(p, 2)
		var event := InputEventMouseButton.new()
		event.position = Gestures._feet(p.selection, 2) + Vector2.UP * 6
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
		event.double_click = true
		p.get_viewport().push_input(event, true)
		Gestures._button(p.get_viewport(), event.position, false)
		await _refresh(p)
		if p.selection.selected_ids() != [1, 2]:
			return "Double click mixed groups for %s." % role
	await Mouse.choose(p, &"")
	s.runner.step()
	if s.world.character(1).profession_id or s.world.character(2).profession_id or s.world.character(3).profession_id != &"baker":
		return "Cannot clear profession for selected women."
	return ""


static func delivery_panel(scene: Node) -> String:
	const Logistics := preload("res://tests/logistics_tests.gd")
	var panel: Management = scene.get_node("HUD/WorkPanel")
	var s := Logistics._setup(scene)
	s.set_physics_process(false)
	await _refresh(panel)
	Buttons._click(scene.get_node("HUD/Plans")._build)
	var trip := Logistics._loaded(s)
	if trip == null:
		return "Missing test delivery."
	var site := s.world.buildings[trip.destination_id]
	var other := Jobs._site(s, 7)
	Mouse._click_cell(panel, site.cell)
	await _refresh(panel)
	Buttons._click(panel._site_tabs.get_child(3))
	await _refresh(panel)
	if not panel._details.text.contains("Deski × 4") or not panel._details.text.contains("W drodze") or not panel._details.text.contains("Magazyn startowy"):
		return "Missing live delivery route: " + panel._details.text
	if not panel._inventory.text.contains("Przyjęcie: Deski × 4"):
		return "Missing inbound reservation."
	s.runner.set_speed(0)
	Buttons._click(panel._cancel_plan)
	await _refresh(panel)
	if not panel._cancel_plan.disabled or not s.world.buildings.has(site.id) or s.world.pending_commands.size() != 1:
		return "Cancellation bypassed pause."
	s.runner.set_speed(1)
	Jobs._advance(s, 900)
	await _refresh(panel)
	if s.world.buildings.has(site.id) or not s.world.buildings.has(other) or s.inventory.get_available(s.world.warehouse_id, &"plank") != 20:
		return "Wrong plan cancelled or cargo lost."
	return ""


static func recipe_shortage(scene: Node) -> String:
	var panel: Management = scene.get_node("HUD/WorkPanel")
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	await _refresh(panel)
	Buttons._click(scene.get_node("HUD/Plans")._build)
	var bakery := preload("res://tests/food_chain_tests.gd")._open(s, &"bakery", 9)
	s.runner.submit_assignment(1, &"baker", bakery.id)
	s.inventory.add_stock(bakery.input_inventory_id, &"flour", 1, &"import")
	s.runner.step()
	Mouse._click_cell(panel, bakery.cell)
	await _refresh(panel)
	Buttons._click(panel._site_tabs.get_child(2))
	await _refresh(panel)
	for expected in ["Mąka × 1", "Woda × 1", "Cykl: 10 min", "Piekarz"]:
		if not panel._details.text.contains(expected):
			return "Wrong bakery information: " + panel._details.text
	return ""
