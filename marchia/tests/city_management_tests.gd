extends RefCounted

const Model := preload("res://scripts/presentation/city_management_model.gd")
const CityUI := preload("res://scripts/presentation/city_management_ui.gd")
const Jobs := preload("res://tests/job_tests.gd")
const Factory := preload("res://tests/production_tests.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")
const Gestures := preload("res://tests/selection_tests.gd")
const Entry := Model.Inventory.Entry


static func _amount(model: Model, id: StringName) -> int:
	for row in model.goods():
		if row.id == id:
			return row.amount
	return -1


static func projections(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var model := Model.new(s)
	if model.residents().size() != 2 or model.residents(&"all", &"homeless").size() != 2 \
			or not model.residents(&"farmer").is_empty() or not model.residents(&"all", &"housed").is_empty():
		return "Resident ownership, profession or housing filter failed."
	var housing := model.catalog(&"housing")
	if model.catalog().size() != Model.Buildings.DEFINITIONS.size() or housing.size() != 1 \
			or housing[0].id != &"hut" or housing[0].cost != Model.Buildings.DEFINITIONS[&"hut"].construction_cost:
		return "Catalog differs from the building definitions."
	if _amount(model, &"plank") != 20:
		return "Initial depot missing from goods."
	var inv := s.inventory
	if inv.initialize_backpack(1, 5, {&"shield": 1}) != &"accepted":
		return "Cannot initialize test backpack."
	var pack := s.world.character(1).inventory_id
	if inv.equip(1, pack, &"shield", &"off_hand") != &"accepted" or _amount(model, &"shield") != 1:
		return "Equipped goods not counted exactly once."
	var depot := s.world.warehouse_id
	if inv.reserve_bundle(9000, [Entry.new(depot, &"plank", 1)], [Entry.new(pack, &"plank", 1)]) != &"accepted":
		return "Cannot reserve test transfer."
	if _amount(model, &"plank") != 20:
		return "Reservations counted as physical stock or deducted from it."
	if inv.transfer_reserved(depot, pack, &"plank", 1, 9000) != &"accepted" or _amount(model, &"plank") != 20:
		return "Transferred cargo counted incorrectly."
	var stores := model.stores()
	var capacity := s.world.inventory(depot).capacity
	if stores.size() != 1 or stores[0].stocks.get(&"plank", 0) != 19 \
			or not is_equal_approx(float(stores[0].fill), 1900.0 / capacity):
		return "Warehouse fill or physical contents incorrect."
	var site := Factory._factory(s, &"sawmill", 9)
	if site == null:
		return "Cannot create production fixture."
	var statuses := model.production_status(site)
	if not statuses.has(&"no_worker") or not statuses.has(&"no_input"):
		return "Missing worker or input shortage not reported."
	if inv.add_stock(site.output_inventory_id, &"plank", 12, &"production") != &"accepted":
		return "Cannot fill test output buffer."
	statuses = model.production_status(site)
	if not statuses.has(&"output_full") or not statuses.has(&"no_worker") or _amount(model, &"plank") != 32:
		return "Full output or goods aggregation incorrect."
	var rows := model.production()
	if rows.size() != 1 or rows[0].id != site.id or rows[0].output.stocks.get(&"plank", 0) != 12:
		return "Production inventory projection missing."
	if not preload("res://tests/storage_tests.gd")._balanced(s):
		return "Read-model queries changed the stock ledger."
	return ""


static func views(scene: Node) -> String:
	var city: CityUI = scene.get_node("HUD/CityManagement")
	var s := city.selection.session
	s.set_physics_process(false)
	var tree := scene.get_tree()
	await tree.process_frame
	await tree.process_frame
	city.selection.inspect_worker(1)
	Buttons._click(city.menu_buttons[&"population"])
	await tree.process_frame
	if not city.window.visible or city.mode != &"population" or city.table.get_root().get_child_count() != 20:
		return "Population view did not open with twenty residents."
	if city.age_filter.disabled or city.skill_filter.disabled or not city.skill_min_filter.disabled:
		return "Age/skill filter availability is incorrect."
	# Verify actual display labels and an active age filter before the original skill test.
	var first := city.table.get_root().get_first_child()
	var citizen := s.world.character(int(first.get_metadata(0)))
	if first.get_text(0) != citizen.display_name():
		return "Population view omitted age or gender."
	city.age_filter.select(1) # no underage citizens in the initial sandbox
	city._filter_changed(1)
	if city.table.get_root().get_child_count() != 0:
		return "Age filter did not remove adult citizens."
	city.age_filter.select(0)
	city._filter_changed(0)
	if city.table.get_root().get_child_count() != 20:
		return "Clearing the age filter did not restore the population."
	var learned := Model.State.Skills.definition(&"construction").xp_for_level(25)
	if s.characters.add_skill_xp(1, &"construction", learned) != learned:
		return "Cannot prepare trained resident."
	var skill_index := -1
	for index in city.skill_filter.item_count:
		if city.skill_filter.get_item_metadata(index) == &"construction":
			skill_index = index
	if skill_index < 0:
		return "Construction missing from skill filter."
	city.skill_filter.select(skill_index)
	city._filter_changed(skill_index)
	var trained := city.table.get_root().get_first_child()
	if city.skill_min_filter.disabled or city.table.get_root().get_child_count() != 1 or trained == null \
			or trained.get_metadata(0) != 1 or not trained.get_text(2).contains("25/100"):
		return "Skill filter did not show the actual trained resident."
	city.skill_filter.select(0)
	city._filter_changed(0)
	city.housing_filter.select(1)
	city._filter_changed(1)
	if city.table.get_root().get_child_count() != 0:
		return "Housing filter did not remove homeless residents."
	Buttons._click(city.menu_buttons[&"goods"])
	await tree.process_frame
	city.search_filter.text = "Deski"
	city._search_changed("Deski")
	var item := city.table.get_root().get_first_child()
	if city.table.get_root().get_child_count() != 1 or item == null or item.get_text(2) != "100":
		return "Goods search did not return the initial planks."
	city.search_filter.text = ""
	city.sort_filter.select(2)
	city._filter_changed(2)
	if city.table.get_root().get_first_child().get_metadata(0) != &"plank":
		return "Goods quantity sorting failed."
	Buttons._click(city.tabs.get_child(1) as Button)
	await tree.process_frame
	item = city.table.get_root().get_first_child()
	if city.goods_tab != 1 or item == null or not item.get_text(1).begins_with("20%"):
		return "Warehouse tab did not show 100/500 used capacity."
	Buttons._click(city.tabs.get_child(2) as Button)
	await tree.process_frame
	if city.goods_tab != 2 or city.table.get_root().get_child_count() != 0:
		return "Production tab should be empty at sandbox start."
	if not s.world.pending_commands.is_empty() or not s.world.buildings.is_empty() \
			or city.selection.selected_ids() != [1] or city.plans.active:
		return "City menu input leaked into the world."
	Gestures._key(city.get_viewport(), KEY_ESCAPE)
	if city.window.visible:
		return "Escape did not close the city window."
	return ""
