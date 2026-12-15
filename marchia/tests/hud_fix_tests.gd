extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Food := preload("res://tests/food_chain_tests.gd")
const Storage := preload("res://tests/storage_tests.gd")
const LogisticsTests := preload("res://tests/logistics_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const CharacterPanel := preload("res://scripts/presentation/character_work_panel.gd")
const Session := Jobs.Session
const State := Session.State


static func _cell_text(cell: PanelContainer) -> String:
	return (cell.get_node("Content/Item") as Label).text


static func inventory_grid(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var panel: CharacterPanel = scene.get_node("HUD/WorkPanel")
	var tree := scene.get_tree()
	if s.inventory.initialize_backpack(1, 10, {&"shield": 1, &"bread": 1, &"water": 2}) != &"accepted":
		return "Cannot initialize test pack."
	var pack := s.world.character(1).inventory_id
	if s.inventory.equip(1, pack, &"shield", &"off_hand") != &"accepted":
		return "Cannot equip test shield."
	panel.selection.inspect_worker(1)
	await tree.process_frame
	await tree.process_frame
	if (panel._pack_tabs.get_child(0) as Button).text != "Ekwipunek" \
			or not panel._equipment_grid.is_visible_in_tree() or panel._equipment_cells.size() != 5 \
			or panel._equipment_grid.columns != 3 or _cell_text(panel._equipment_cells[&"off_hand"]) != "Tarcza" \
			or panel._inventory.visible:
		return "Anatomical equipment layout or equipped item is missing."
	Buttons._click(panel._pack_tabs.get_child(1) as Button)
	await tree.process_frame
	await tree.process_frame
	if not panel._bag_panel.is_visible_in_tree() or panel._bag_grid.columns != 2 \
			or panel._bag_grid.get_child_count() != 6 or panel._equipment_grid.visible \
			or _cell_text(panel._bag_cells[0]) != "Chleb" or _cell_text(panel._bag_cells[1]) != "Woda ×2" \
			or _cell_text(panel._held_cell) != "—":
		return "Six-cell pack or separate held item is incorrect."
	if not s.world.pending_commands.is_empty() or not Storage._balanced(s):
		return "Inventory presentation mutated the world."
	# Reuse a real loaded delivery, not a mock inventory; its cargo must be shown once.
	s = LogisticsTests._setup(scene)
	s.set_physics_process(false)
	var loaded := LogisticsTests._loaded(s)
	if loaded == null:
		return "Cannot create a loaded delivery for HUD test."
	panel.selection.inspect_worker(1)
	await tree.process_frame
	await tree.process_frame
	if panel._pack_tab != 1:
		Buttons._click(panel._pack_tabs.get_child(1) as Button)
		await tree.process_frame
		await tree.process_frame
	if _cell_text(panel._held_cell) != "Deski ×%d" % loaded.amount:
		return "Loaded cargo missing from held-item slot."
	for cell in panel._bag_cells:
		if _cell_text(cell).contains("Deski"):
			return "The same loaded cargo also appears in the backpack."
	return "" if Storage._balanced(s) else "Cargo HUD changed the stock ledger."


static func personal_drink(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var unit := s.world.character(1)
	if s.inventory.initialize_backpack(1, 5, {&"water": 1}) != &"accepted":
		return "Cannot initialize personal water."
	unit.thirst_minutes = 1
	s.runner.set_speed(0)
	Jobs._advance(s, 60)
	if unit.thirst_minutes != 1 or s.inventory.ledger_balance(&"water") != 1:
		return "Thirst or consumption advanced during pause."
	s.runner.set_speed(1)
	Jobs._advance(s, 30)
	if unit.thirst_minutes != State.RESIDENT.drink_minutes or unit.active_job_id \
			or s.inventory.ledger_balance(&"water") or not Storage._balanced(s):
		return "Water in personal backpack was not consumed once."
	if unit.food_minutes != State.RESIDENT.meal_minutes - 1:
		return "Drinking unexpectedly changed the food need."
	return ""


static func last_water(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var w := s.world
	var depot := w.warehouse_id
	if s.inventory.consume(depot, &"plank", 1, &"export") != &"accepted" \
			or s.inventory.add_stock(depot, &"water", 1, &"import") != &"accepted":
		return "Cannot create one available unit of water."
	w.character(1).thirst_minutes = 0
	w.character(2).thirst_minutes = 0
	Jobs._advance(s, 6)
	var task: State.JobState = w.jobs.get(w.character(1).active_job_id)
	if task == null or task.kind != &"meal" or task.item_id != &"water" \
			or w.character(2).drink_issue != &"no_water" or w.character(2).need_issue != &"":
		return "Two residents could claim the same water or thirst overwrote hunger status."
	if s.inventory.get_available(depot, &"water") or w.inventory(depot).stacks.get(&"water") != 1:
		return "Water disappeared before physical pickup."
	s.runner.jobs.interrupt(w.character(1), &"direct_order")
	if not w.reservations.is_empty() or s.inventory.get_available(depot, &"water") != 1:
		return "Interrupted drink retained a reservation."
	Jobs._advance(s, 900)
	if not w.character(1).thirst_minutes or w.character(2).thirst_minutes \
			or s.inventory.ledger_balance(&"water") or not w.reservations.is_empty() or not Storage._balanced(s):
		return "Last water was lost, duplicated or did not satisfy thirst."
	return ""


static func drink_from_well(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var w := s.world
	var well := Food._open(s, &"well", 10)
	if well == null or s.inventory.add_stock(well.output_inventory_id, &"water", 1, &"production") != &"accepted":
		return "Cannot create a well with produced water."
	w.character(1).thirst_minutes = 0
	Jobs._advance(s, 6)
	var task: State.JobState = w.jobs.get(w.character(1).active_job_id)
	if task == null or task.item_id != &"water" or task.source_id != well.output_inventory_id:
		return "Produced water at the well was not recognized."
	Jobs._advance(s, 900)
	if not w.character(1).thirst_minutes or s.inventory.ledger_balance(&"water") or not Storage._balanced(s):
		return "Well water was not physically consumed."
	return ""
