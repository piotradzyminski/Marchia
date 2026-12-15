extends "res://scripts/presentation/work_panel.gd"
## Read-only character HUD. Building/storage and assignment controls remain in the base.

const InventoryDefs := preload("res://scripts/inventory/inventory_system.gd")
const SLOT_SIZE := Vector2(62, 33)
const BAG_COLUMNS := 2
const BAG_ROWS := 3
const POLISH_ALPHABET := "aąbcćdeęfghijklłmnńoópqrsśtuvwxyzźż"

var _health_row := HBoxContainer.new()
var _health_bar := ProgressBar.new()
var _health_value := Label.new()
var _needs_box := VBoxContainer.new()
var _need_bars: Dictionary[StringName, ProgressBar] = {}
var _need_values: Dictionary[StringName, Label] = {}
var _skill_sort := HBoxContainer.new()
var _sort_alpha: Button
var _sort_level: Button
var _sort_by_level := true
var _sort_descending := true
var _skills_list := RichTextLabel.new()
var _equipment_grid := GridContainer.new()
var _equipment_cells: Dictionary[StringName, PanelContainer] = {}
var _bag_panel := HBoxContainer.new()
var _bag_grid := GridContainer.new()
var _bag_cells: Array[PanelContainer] = []
var _held_cell: PanelContainer


func _ready() -> void:
	super._ready()
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	(_pack_tabs.get_child(0) as Button).text = tr("Ekwipunek")
	var detail := _unit_tabs.get_parent() as VBoxContainer
	_make_health(detail)
	_make_needs(detail)
	_make_skills(detail)
	_make_equipment(_pack_tabs.get_parent() as VBoxContainer)
	_show_character_controls(false)


func _guard(control: Control) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.mouse_force_pass_scroll_events = false
	control.gui_input.connect(selection.on_panel_input)


func _caption(text: String, font_size: int = 12) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _bar(bar: ProgressBar, color: Color) -> void:
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 12)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var background := StyleBoxFlat.new()
	background.bg_color = Color("26333c")
	background.set_corner_radius_all(2)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _make_health(detail: VBoxContainer) -> void:
	_health_row.name = "HealthRow"
	detail.add_child(_health_row)
	detail.move_child(_health_row, _unit_tabs.get_index())
	_health_row.add_child(_caption(tr("HP")))
	_bar(_health_bar, Color("62b77e"))
	_health_bar.name = "HealthBar"
	_health_row.add_child(_health_bar)
	_health_value.name = "HealthValue"
	_health_value.custom_minimum_size.x = 64
	_health_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_health_value.add_theme_font_size_override("font_size", 12)
	_health_value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health_row.add_child(_health_value)


func _make_needs(detail: VBoxContainer) -> void:
	_needs_box.name = "NeedBars"
	_needs_box.add_theme_constant_override("separation", 2)
	detail.add_child(_needs_box)
	detail.move_child(_needs_box, _details.get_index())
	var labels := {&"food": tr("Jedzenie"), &"thirst": tr("Pragnienie"), &"sleep": tr("Sen")}
	var colors := {&"food": Color("c59b52"), &"thirst": Color("549cca"), &"sleep": Color("a592cb")}
	for id: StringName in labels:
		var row := HBoxContainer.new()
		_needs_box.add_child(row)
		var label := _caption(labels[id])
		label.custom_minimum_size.x = 80
		row.add_child(label)
		var bar := ProgressBar.new()
		_bar(bar, colors[id])
		row.add_child(bar)
		_need_bars[id] = bar
		var value := _caption("")
		value.custom_minimum_size.x = 42
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(value)
		_need_values[id] = value


func _make_skills(detail: VBoxContainer) -> void:
	_skill_sort.name = "SkillSort"
	detail.add_child(_skill_sort)
	detail.move_child(_skill_sort, _details.get_index())
	_sort_alpha = _button(&"SortAlpha", tr("A–Z"))
	_sort_level = _button(&"SortValue", tr("Wartość ↓"))
	_sort_alpha.toggle_mode = true
	_sort_level.toggle_mode = true
	_sort_alpha.pressed.connect(_sort_skills.bind(false))
	_sort_level.pressed.connect(_sort_skills.bind(true))
	_skill_sort.add_child(_sort_alpha)
	_skill_sort.add_child(_sort_level)
	_skills_list.name = "SkillList"
	_text(detail, _skills_list)
	_skills_list.bbcode_enabled = false
	_skills_list.mouse_force_pass_scroll_events = false
	detail.move_child(_skills_list, _details.get_index() + 1)
	_update_sort_buttons()


func _sort_skills(by_level: bool) -> void:
	if _sort_by_level == by_level:
		_sort_descending = not _sort_descending
	else:
		_sort_by_level = by_level
		_sort_descending = by_level
	_update_sort_buttons()
	_skills_list.get_v_scroll_bar().value = 0


func _update_sort_buttons() -> void:
	_sort_alpha.set_pressed_no_signal(not _sort_by_level)
	_sort_level.set_pressed_no_signal(_sort_by_level)
	_sort_alpha.text = tr("Z–A") if not _sort_by_level and _sort_descending else tr("A–Z")
	_sort_level.text = tr("Wartość ↑") if _sort_by_level and not _sort_descending else tr("Wartość ↓")


func _slot(title: String = "") -> PanelContainer:
	var cell := PanelContainer.new()
	cell.custom_minimum_size = SLOT_SIZE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1c303c")
	style.border_color = Color("57717c")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(2)
	cell.add_theme_stylebox_override("panel", style)
	_guard(cell)
	var content := VBoxContainer.new()
	content.name = "Content"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 0)
	cell.add_child(content)
	var caption := _caption(title, 10)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	caption.add_theme_color_override("font_color", Color("9ac1d5"))
	content.add_child(caption)
	var item := _caption("—", 10)
	item.name = "Item"
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	content.add_child(item)
	return cell


func _set_slot(cell: PanelContainer, item: StringName, amount: int = 1, locked: bool = false) -> void:
	var label := cell.get_node("Content/Item") as Label
	var text := tr("Zajęta") if locked else (_item(item) if item else "—")
	if item and not locked and amount > 1:
		text += " ×%d" % amount
	if label.text != text:
		label.text = text
	cell.tooltip_text = text if not locked else tr("Zajęta przez broń dwuręczną: %s") % _item(item)


func _make_equipment(stock: VBoxContainer) -> void:
	_equipment_grid.name = "EquipmentGrid"
	_equipment_grid.columns = 3
	_equipment_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_equipment_grid.add_theme_constant_override("h_separation", 2)
	_equipment_grid.add_theme_constant_override("v_separation", 2)
	stock.add_child(_equipment_grid)
	stock.move_child(_equipment_grid, _inventory.get_index())
	var layout: Array[StringName] = [&"", &"head", &"", &"off_hand", &"torso", &"main_hand", &"", &"legs", &""]
	for slot_id in layout:
		if slot_id == &"":
			var spacer := Control.new()
			spacer.custom_minimum_size = SLOT_SIZE
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_equipment_grid.add_child(spacer)
		else:
			var cell := _slot(tr(SLOTS[slot_id]))
			cell.name = String(slot_id)
			_equipment_grid.add_child(cell)
			_equipment_cells[slot_id] = cell
	_bag_panel.name = "BackpackPanel"
	_bag_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bag_panel.add_theme_constant_override("separation", 4)
	stock.add_child(_bag_panel)
	stock.move_child(_bag_panel, _inventory.get_index())
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(2 * SLOT_SIZE.x + 16, 3 * SLOT_SIZE.y + 4)
	_guard(scroll)
	_bag_panel.add_child(scroll)
	_bag_grid.name = "BackpackGrid"
	_bag_grid.columns = BAG_COLUMNS
	_bag_grid.add_theme_constant_override("h_separation", 2)
	_bag_grid.add_theme_constant_override("v_separation", 2)
	scroll.add_child(_bag_grid)
	_resize_bag(BAG_COLUMNS * BAG_ROWS)
	var held := VBoxContainer.new()
	held.add_theme_constant_override("separation", 2)
	_bag_panel.add_child(held)
	var title := _caption(tr("Trzymany"), 11)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	held.add_child(title)
	_held_cell = _slot(tr("Przedmiot"))
	_held_cell.name = "HeldItem"
	held.add_child(_held_cell)


func _resize_bag(count: int) -> void:
	# A UI grid is not a new storage capacity rule; custom larger packs can scroll.
	var cell_count := maxi(BAG_COLUMNS * BAG_ROWS, ceili(float(count) / BAG_COLUMNS) * BAG_COLUMNS)
	while _bag_cells.size() < cell_count:
		var cell := _slot(str(_bag_cells.size() + 1))
		_bag_grid.add_child(cell)
		_bag_cells.append(cell)
	while _bag_cells.size() > cell_count:
		var cell: PanelContainer = _bag_cells.pop_back()
		_bag_grid.remove_child(cell)
		cell.queue_free()


func _update_equipment(unit: State.CharacterState) -> void:
	var main: StringName = unit.equipment.get(&"main_hand", &"")
	var two_handed := false
	for definition: InventoryDefs.Item in InventoryDefs.ITEMS:
		if definition.id == main:
			two_handed = definition.two_handed
			break
	for id: StringName in _equipment_cells:
		var item: StringName = unit.equipment.get(id, &"")
		if id == &"off_hand" and two_handed and not item:
			_set_slot(_equipment_cells[id], main, 1, true)
		else:
			_set_slot(_equipment_cells[id], item)


func _update_bag(unit: State.CharacterState) -> void:
	var held: State.JobState = session.world.jobs.get(unit.recovery_job_id if unit.recovery_job_id else unit.active_job_id)
	if held != null and not held.loaded:
		held = null
	var pack := session.world.inventory(unit.inventory_id)
	var rows: Array[Dictionary] = []
	if pack != null:
		for id: StringName in pack.stacks:
			var quantity: int = pack.stacks[id]
			if held != null and held.item_id == id:
				quantity -= held.amount
			if quantity > 0:
				rows.append({"id": id, "amount": quantity})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a.id) < String(b.id))
	_resize_bag(rows.size())
	for i in _bag_cells.size():
		if i < rows.size():
			_set_slot(_bag_cells[i], rows[i].id, rows[i].amount)
		else:
			_set_slot(_bag_cells[i], &"")
	_set_slot(_held_cell, held.item_id if held else &"", held.amount if held else 0)


func _show_character_controls(active: bool) -> void:
	_health_row.visible = active
	_needs_box.visible = active and _unit_tab == 0
	_skill_sort.visible = active and _unit_tab == 2
	_skills_list.visible = active and _unit_tab == 2
	_equipment_grid.visible = active and _pack_tab == 0
	_bag_panel.visible = active and _pack_tab == 1
	_inventory.visible = not active
	if active and _unit_tab == 2:
		_details.hide()


func _update_need(id: StringName, current: int, maximum: int) -> void:
	var bar := _need_bars[id]
	bar.max_value = maxi(1, maximum)
	bar.value = clampi(current, 0, maximum)
	_need_values[id].text = "%d%%" % ceili(100.0 * bar.value / bar.max_value)


func _needs_text(unit: State.CharacterState) -> String:
	var rows := PackedStringArray()
	rows.append(tr("Chata %d") % unit.home_id if unit.home_id else tr("Brak miejsca w chacie"))
	if not unit.food_minutes:
		rows.append(tr("Głód · wydajność pracy %d%%") % State.RESIDENT.hungry_efficiency)
	var task: State.JobState = session.world.jobs.get(unit.active_job_id)
	if task != null and task.kind in [&"meal", &"rest"]:
		rows.append(_status(unit))
	else:
		match unit.need_issue:
			&"no_bread": rows.append(tr("Brak chleba w magazynach."))
			&"pack_full": rows.append(tr("Brak miejsca w plecaku na jedzenie."))
			&"no_route": rows.append(tr("Brak dojścia. Ponowię próbę."))
	if not unit.thirst_minutes:
		match unit.drink_issue:
			&"no_water": rows.append(tr("Brak wody."))
			&"pack_full": rows.append(tr("Brak miejsca w plecaku na wodę."))
			&"no_route": rows.append(tr("Brak dojścia do wody."))
	return "\n".join(rows)


func _status(unit: State.CharacterState) -> String:
	var job: State.JobState = session.world.jobs.get(unit.active_job_id)
	if job != null and job.kind == &"meal" and job.item_id == &"water":
		return tr("W drodze po wodę")
	return super._status(unit)


func _home_details(site: State.BuildingState) -> String:
	var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
	var occupants := PackedStringArray()
	for id in session.world.character_ids():
		var person := session.world.character(id)
		if person.alive and person.owner_id == site.owner_id and person.home_id == site.id:
			occupants.append("%s · #%d" % [person.character_name, id])
	var rows := PackedStringArray([tr("Zajęte miejsca: %d/%d") % [occupants.size(), definition.beds_for_level(site.level)]])
	rows.append_array(occupants)
	var pantry := session.world.inventory(site.input_inventory_id)
	if pantry != null:
		rows.append(tr("Zapasy:"))
		for item in pantry.allowed_goods:
			rows.append(tr("%s: %d/%d · w drodze: %d") % [_item(item), pantry.stacks.get(item, 0), pantry.item_limits.get(item, 0), pantry.reserved_in.get(item, 0)])
	return "\n".join(rows)


func _building(site: State.BuildingState) -> void:
	super._building(site)
	if site == null or site.def_id != &"hut" or site.stage != &"operational":
		return
	if _upgrade.visible:
		var definition: Buildings.Definition = Buildings.DEFINITIONS[site.def_id]
		_upgrade.tooltip_text = tr("Chata II · %d miejsc mieszkalnych") % definition.beds_for_level(2)
	if _site_tab == 0:
		_details.text = _home_details(site)


func _process(delta: float) -> void:
	super._process(delta)
	var unit := session.world.character(_worker) if visible and not _site_id and _worker else null
	var active := unit != null and unit.alive
	_show_character_controls(active)
	if not active:
		return
	if _ids.size() == 1:
		_title.text = "%s · #%d" % [unit.character_name, unit.id]
	_health_bar.max_value = unit.max_health()
	_health_bar.value = unit.health
	_health_value.text = "%d/%d" % [unit.health, unit.max_health()]
	if _pack_tab == 0:
		_update_equipment(unit)
	else:
		_update_bag(unit)
	if _unit_tab == 0:
		_update_need(&"food", unit.food_minutes, State.RESIDENT.meal_minutes)
		_update_need(&"thirst", unit.thirst_minutes, State.RESIDENT.drink_minutes)
		_update_need(&"sleep", unit.awake_left, State.RESIDENT.awake_minutes)
	elif _unit_tab == 2:
		var text := _skill_text(unit)
		if _skills_list.text != text:
			_skills_list.text = text
	elif _unit_tab == 3:
		var label := tr("Mieszkanka %d") if unit.is_female else tr("Mieszkaniec %d")
		_details.text = "%s · %s\n" % [unit.character_name, label % unit.id] \
			+ tr("Udźwig: %d") % unit.cargo_limit() \
			+ "\nSTR %d · DEX %d · CON %d · PER %d" % [unit.strength, unit.dexterity, unit.constitution, unit.perception] \
			+ "\nINT %d · CHA %d · WIL %d · AGI %d" % [unit.intelligence, unit.charisma, unit.willpower, unit.agility] \
			+ "\n" + tr("Tempo ruchu: %d%% · Rozkazy: %d") % [roundi(100.0 * unit.movement_multiplier()), unit.order_queue.size()]


func _alphabetical(a: String, b: String) -> bool:
	var left := a.to_lower()
	var right := b.to_lower()
	for i in mini(left.length(), right.length()):
		if left[i] == right[i]:
			continue
		var x := POLISH_ALPHABET.find(left[i])
		var y := POLISH_ALPHABET.find(right[i])
		if x >= 0 and y >= 0:
			return x < y
		return left[i] < right[i]
	return left.length() < right.length()


func _skill_text(unit: State.CharacterState) -> String:
	var skills: Array[Dictionary] = []
	for id: StringName in State.Skills.DEFINITIONS:
		var definition := State.Skills.definition(id)
		var level := unit.skill_level(id)
		if definition != null and level > 0:
			skills.append({"name": tr(definition.name_key), "level": level})
	skills.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if _sort_by_level and a.level != b.level:
			return a.level > b.level if _sort_descending else a.level < b.level
		if not _sort_by_level and _sort_descending:
			return _alphabetical(b.name, a.name)
		return _alphabetical(a.name, b.name))
	var rows := PackedStringArray()
	for entry in skills:
		rows.append("%d - %s" % [entry.level, entry.name])
	return "\n".join(rows)
