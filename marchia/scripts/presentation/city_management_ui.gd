extends Control

const Model := preload("res://scripts/presentation/city_management_model.gd")
const Selection := preload("res://scripts/presentation/selection.gd")
const Plans := preload("res://scenes/debug/building_plans.gd")
const Work := preload("res://scripts/presentation/work_panel.gd")
const Skills := Model.State.Skills
const CATEGORY_NAMES := {&"housing": "Mieszkalne", &"food": "Żywność",
	&"resources": "Surowce", &"industry": "Przemysł", &"storage": "Magazynowanie",
	&"infrastructure": "Infrastruktura", &"other": "Pozostałe",
	&"material": "Materiały i zapasy", &"equipment": "Wyposażenie"}
const BUILD_CATEGORY_ORDER: Array[StringName] = [&"housing", &"food", &"resources", &"industry", &"storage", &"infrastructure", &"other"]
const STATUS_NAMES := {&"no_worker": "Brak pracownika", &"output_full": "Brak miejsca w magazynie",
	&"no_input": "Brak surowców", &"depleted": "Brak surowców (wyczerpane źródło)",
	&"source_busy": "Źródło zarezerwowane", &"target_reached": "Osiągnięto docelowy zapas",
	&"production_paused": "Produkcja wstrzymana", &"working": "Produkcja aktywna",
	&"approaching": "Pracownik w drodze", &"waiting": "Oczekiwanie na pracownika",
	&"construction": "W budowie", &"upgrading": "Modernizacja", &"no_recipe": "Brak receptury",
	&"invalid_target": "Nieprawidłowy magazyn", &"occupied": "Cykl zajęty"}
const MODE_NAMES := {&"population": "Spis ludności", &"build": "Menu budowy", &"goods": "Spis towarów", &"party": "Drużyna"}
const PARTY_CHECK_COLUMN := 5
const ICONS := {
	&"population": '<circle cx="8" cy="7" r="3"/><circle cx="17" cy="8" r="2.5"/><path d="M2 20v-3a6 6 0 0 1 12 0v3M15 13a5 5 0 0 1 7 5v2"/>',
	&"build": '<path d="M2 11L12 3l10 8M5 10v11h14V10M10 21v-7h4v7"/>',
	&"goods": '<path d="M3 7l9-4 9 4v12l-9 3-9-3zM3 7l9 4 9-4M12 11v11M7 5l9 4"/>',
	&"party": '<path d="M6 3h12v18l-6-4-6 4zM12 6v7M8.5 9.5h7"/>'}

@onready var selection: Selection = $"../Selection"
@onready var plans: Plans = $"../Plans"
var model: Model
var mode: StringName = &""
var goods_tab := 0
var party_tab := 0 # 0 = marked citizens, 1 = all citizens
var menu_buttons: Dictionary[StringName, Button] = {}
var debug_checkbox := CheckBox.new()
var window := PanelContainer.new()
var title := Label.new()
var tabs := HBoxContainer.new()
var party_tabs := HBoxContainer.new()
var select_party_button := Button.new()
var filters := HBoxContainer.new()
var notice := Label.new()
var table := Tree.new()
var build_button := Button.new()
var role_filter: OptionButton
var housing_filter: OptionButton
var age_filter: OptionButton
var skill_filter: OptionButton
var skill_min_filter: OptionButton
var category_filter: OptionButton
var sort_filter: OptionButton
var search_filter: LineEdit
var _last_rows: Array[Dictionary] = []
var _build_expanded: Dictionary[StringName, bool] = {}
var _refresh_elapsed := 0.0


func _ready() -> void:
	model = Model.new(selection.session)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rail := PanelContainer.new()
	rail.name = "CityMenuRail"
	add_child(rail)
	rail.position = Vector2(12, 64)
	_style(rail)
	var buttons := VBoxContainer.new()
	rail.add_child(buttons)
	for id: StringName in MODE_NAMES:
		var button := Button.new()
		button.name = String(id)
		button.custom_minimum_size = Vector2(40, 40)
		button.icon = _icon(id)
		button.tooltip_text = tr(MODE_NAMES[id])
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_open.bind(id))
		buttons.add_child(button)
		menu_buttons[id] = button
	var debug_label := Label.new()
	debug_label.text = tr("DEBUG")
	debug_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	debug_label.add_theme_font_size_override("font_size", 10)
	buttons.add_child(debug_label)
	var debug_row := HBoxContainer.new()
	debug_row.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_child(debug_row)
	debug_checkbox.name = "DebugCheckbox"
	debug_checkbox.focus_mode = Control.FOCUS_NONE
	debug_checkbox.tooltip_text = tr("Pokaż numery i dane techniczne budynków na mapie")
	debug_checkbox.set_pressed_no_signal(false)
	debug_checkbox.toggled.connect(plans.set_debug_labels)
	debug_row.add_child(debug_checkbox)
	plans.set_debug_labels(false)
	_guard(rail)

	window.name = "CityMenuWindow"
	add_child(window)
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	window.offset_left = 70
	window.offset_top = 64
	window.offset_right = -12
	window.offset_bottom = -205
	_style(window)
	var body := VBoxContainer.new()
	window.add_child(body)
	var header := HBoxContainer.new()
	body.add_child(header)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 19)
	header.add_child(title)
	var close := Button.new()
	close.text = "×"
	close.tooltip_text = tr("Zamknij")
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	header.add_child(close)
	body.add_child(tabs)
	for caption: String in ["Towary", "Magazyny", "Produkcja"]:
		var button := Button.new()
		button.text = tr(caption)
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_switch_goods.bind(tabs.get_child_count()))
		tabs.add_child(button)
	party_tabs.name = "PartyTabs"
	body.add_child(party_tabs)
	for caption: String in ["Drużyna", "Obywatele"]:
		var button := Button.new()
		button.text = tr(caption)
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_switch_party.bind(party_tabs.get_child_count()))
		party_tabs.add_child(button)
	body.add_child(filters)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(notice)
	table.name = "CityTable"
	table.hide_root = true
	table.column_titles_visible = true
	table.select_mode = Tree.SELECT_ROW
	table.size_flags_vertical = Control.SIZE_EXPAND_FILL
	table.item_selected.connect(_update_build_button)
	table.item_collapsed.connect(_remember_build_group)
	table.item_activated.connect(_activate_row)
	table.gui_input.connect(_party_row_clicked)
	table.item_edited.connect(_party_member_edited)
	body.add_child(table)
	build_button.text = tr("Wybierz budynek")
	build_button.focus_mode = Control.FOCUS_NONE
	build_button.pressed.connect(_activate_row)
	body.add_child(build_button)
	select_party_button.name = "SelectParty"
	select_party_button.text = tr("Zaznacz drużynę")
	select_party_button.focus_mode = Control.FOCUS_NONE
	select_party_button.pressed.connect(_select_party)
	body.add_child(select_party_button)
	_guard(window)
	selection.session.world_reset.connect(_close)
	_close()


func _style(panel: PanelContainer) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("14212cf5")
	style.border_color = Color("92764d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(7)
	panel.add_theme_stylebox_override("panel", style)


func _icon(id: StringName) -> Texture2D:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#ffda91" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">%s</svg>' % ICONS[id]
	var image := Image.new()
	if image.load_svg_from_string(svg) != OK:
		return null
	return ImageTexture.create_from_image(image)


func _guard(control: Control) -> void:
	control.mouse_force_pass_scroll_events = false
	control.gui_input.connect(selection.on_panel_input)
	for child in control.get_children():
		if child is Control:
			_guard(child)


func _open(id: StringName) -> void:
	if mode == id:
		_close()
		return
	if plans.active:
		plans.cancel_placement()
	mode = id
	for key in menu_buttons:
		menu_buttons[key].set_pressed_no_signal(key == mode)
	window.show()
	_configure()


func _close() -> void:
	mode = &""
	window.hide()
	for button in menu_buttons.values():
		button.set_pressed_no_signal(false)
	_last_rows.clear()


func _unhandled_input(event: InputEvent) -> void:
	if window.visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()


func _switch_goods(index: int) -> void:
	if mode != &"goods" or goods_tab == index:
		return
	goods_tab = index
	_configure()


func _switch_party(index: int) -> void:
	if mode != &"party" or party_tab == index:
		return
	party_tab = index
	_configure()


func _select_party() -> void:
	if mode == &"party" and selection.select_party():
		_close()


func _party_row_clicked(event: InputEvent) -> void:
	if mode != &"party" or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var position: Vector2 = event.position
	# Checkbox clicks only edit membership; the name is the navigation target.
	if table.get_column_at_position(position) != 0:
		return
	var item := table.get_item_at_position(position)
	if item != null and selection.focus_worker(int(item.get_metadata(0))):
		_close()


func _party_member_edited() -> void:
	if mode != &"party" or table.get_edited_column() != PARTY_CHECK_COLUMN:
		return
	var item := table.get_edited()
	if item == null:
		return
	selection.set_party_member(int(item.get_metadata(0)), item.is_checked(PARTY_CHECK_COLUMN))
	# Rebuilding the Tree inside its edit signal can invalidate the edited item.
	_refresh.call_deferred(true)


func _option(caption: String, choices: Dictionary) -> OptionButton:
	var option := OptionButton.new()
	option.tooltip_text = tr(caption)
	option.focus_mode = Control.FOCUS_NONE
	for key in choices:
		option.add_item(tr(choices[key]))
		option.set_item_metadata(option.item_count - 1, key)
	option.select(0)
	option.item_selected.connect(_filter_changed)
	filters.add_child(option)
	_guard(option)
	return option


func _filter_changed(_index: int) -> void:
	if mode == &"population":
		skill_min_filter.disabled = _value(skill_filter) == &"all"
	_refresh(true)


func _value(option: OptionButton) -> StringName:
	return StringName(option.get_selected_metadata()) if option.selected >= 0 else &"all"


func _columns(captions: Array[String], ratios: Array[int]) -> void:
	table.clear()
	table.columns = captions.size()
	for col in captions.size():
		table.set_column_title(col, tr(captions[col]))
		table.set_column_expand(col, true)
		table.set_column_expand_ratio(col, ratios[col])


func _configure() -> void:
	for child in filters.get_children():
		filters.remove_child(child)
		child.queue_free()
	title.text = tr(MODE_NAMES[mode])
	tabs.visible = mode == &"goods"
	for index in tabs.get_child_count():
		var button := tabs.get_child(index) as Button
		button.set_pressed_no_signal(index == goods_tab)
	party_tabs.visible = mode == &"party"
	for index in party_tabs.get_child_count():
		var button := party_tabs.get_child(index) as Button
		button.set_pressed_no_signal(index == party_tab)
	select_party_button.visible = mode == &"party"
	build_button.visible = mode == &"build"
	notice.text = ""
	match mode:
		&"population":
			var roles := {&"all": "Wszystkie zawody", &"": "Bez profesji"}
			roles.merge(Work.ROLES)
			role_filter = _option("Profesja", roles)
			housing_filter = _option("Zamieszkanie", {&"all": "Każde zamieszkanie", &"housed": "Z domem", &"homeless": "Bez domu"})
			age_filter = _option("Wiek", {&"all": "Każdy wiek", &"under18": "Poniżej 18 lat",
				&"18_25": "18–25 lat", &"26_35": "26–35 lat", &"36_50": "36–50 lat", &"51_plus": "51+ lat"})
			var skill_choices := {&"all": "Wszystkie umiejętności"}
			for id: StringName in Skills.DEFINITIONS:
				var definition := Skills.definition(id)
				if definition != null:
					skill_choices[id] = definition.name_key
			skill_filter = _option("Umiejętności", skill_choices)
			skill_min_filter = _option("Minimalna biegłość", {&"1": "Poziom ≥ 1", &"0": "Poziom ≥ 0",
				&"10": "Poziom ≥ 10", &"25": "Poziom ≥ 25", &"50": "Poziom ≥ 50",
				&"75": "Poziom ≥ 75", &"95": "Poziom ≥ 95", &"100": "Poziom = 100"})
			skill_min_filter.disabled = true
			notice.text = tr("Umiejętności niezależne od profesji. Wiek początkowy; starzenie jeszcze nieaktywne.")
			_columns(["Mieszkaniec", "Profesja", "Umiejętności", "Zamieszkanie"], [3, 2, 2, 2])
		&"party":
			_columns(["Obywatel", "HP", "Profesja", "Wyposażenie", "Zajęcie", "W drużynie"], [3, 1, 2, 3, 4, 2])
		&"build":
			var choices := {&"all": "Wszystkie budynki"}
			for category in BUILD_CATEGORY_ORDER:
				if not model.catalog(category).is_empty():
					choices[category] = CATEGORY_NAMES[category]
			category_filter = _option("Przeznaczenie", choices)
			_columns(["Budynek", "Koszt budowy"], [3, 2])
			notice.text = tr("Rozwiń kategorię i wybierz budynek. Shift + LPM pozwala stawiać kolejne plany.")
		&"goods":
			match goods_tab:
				0:
					search_filter = LineEdit.new()
					search_filter.placeholder_text = tr("Szukaj towaru…")
					search_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					search_filter.text_changed.connect(_search_changed)
					filters.add_child(search_filter)
					_guard(search_filter)
					category_filter = _option("Kategoria towaru", {&"all": "Wszystkie towary", &"material": CATEGORY_NAMES[&"material"], &"equipment": CATEGORY_NAMES[&"equipment"]})
					sort_filter = _option("Sortowanie", {&"name_asc": "Nazwa A–Z", &"name_desc": "Nazwa Z–A", &"amount_desc": "Ilość ↓", &"amount_asc": "Ilość ↑"})
					notice.text = tr("Zapasy gracza: magazyny, budowy, plecaki, wyposażenie i odzysk budowlany. Rezerwacje nie są doliczane.")
					_columns(["Towar", "Kategoria", "Ilość"], [3, 2, 1])
				1:
					notice.text = tr("Magazyn startowy, magazyny i spichlerze. Rezerwacja miejsca pokazana oddzielnie.")
					_columns(["Magazyn", "Zapełnienie", "Miejsce w rezerwacji", "Towar", "Ilość"], [3, 2, 2, 3, 1])
				2:
					notice.text = tr("Stan produkcji i fizyczne zapasy wejściowe oraz wyjściowe.")
					_columns(["Budynek", "Surowce / wejście", "Produkty / wyjście", "Stan produkcji"], [2, 2, 2, 4])
	filters.visible = filters.get_child_count() > 0
	_refresh(true)


func _search_changed(_value_text: String) -> void:
	_refresh(true)


func _item(id: StringName) -> String:
	return tr(Work.ITEMS.get(id, String(id)))


func _building(id: StringName) -> String:
	var definition: Model.Buildings.Definition = Model.Buildings.DEFINITIONS.get(id)
	return tr(definition.name_key) if definition != null else String(id)


func _stock_text(stocks: Dictionary) -> String:
	var cells := PackedStringArray()
	var ids := stocks.keys()
	ids.sort()
	for id in ids:
		cells.append("%s × %d" % [_item(id), stocks[id]])
	return ", ".join(cells) if not cells.is_empty() else tr("Pusto")


func _row(cells: Array[String], id: Variant = null) -> Dictionary:
	return {"cells": cells, "id": id}


func _population_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var skill := _value(skill_filter)
	var minimum := int(String(_value(skill_min_filter)))
	for unit in model.residents(_value(role_filter), _value(housing_filter), skill, minimum, _value(age_filter)):
		var role: StringName = unit.role
		var role_name := tr(Work.FEMALE_ROLES.get(role, Work.ROLES.get(role, String(role)))) if unit.female else tr(Work.ROLES.get(role, String(role)))
		rows.append(_row([String(unit.display_name), role_name if role else tr("Bez profesji"), _skill_summary(unit.skills, skill),
			"%s #%d" % [_building(&"hut"), unit.home] if unit.home else tr("Bez domu")], unit.id))
	return rows


func _party_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var ids := selection.session.world.character_ids()
	var members := selection.party_ids()
	ids.sort()
	var panel: Work = $"../WorkPanel"
	for id: int in ids:
		var unit := selection.session.world.character(id)
		if not unit.alive or unit.owner_id != Model.State.PLAYER_ID:
			continue
		var included := members.has(id)
		if party_tab == 0 and not included:
			continue
		var role: StringName = unit.profession_id
		var role_name := tr(Work.FEMALE_ROLES.get(role, Work.ROLES.get(role, String(role)))) if unit.is_female else tr(Work.ROLES.get(role, String(role)))
		var gear := PackedStringArray()
		for slot: StringName in Work.SLOTS:
			var item: StringName = unit.equipment.get(slot, &"")
			if not item.is_empty():
				gear.append(_item(item))
		var row := _row([unit.display_name(), "%d/%d" % [unit.health, unit.max_health()],
			role_name if role else tr("Bez profesji"), ", ".join(gear) if not gear.is_empty() else tr("Brak"),
			panel._status(unit), ""], id)
		row["member"] = included
		rows.append(row)
	return rows


func _skill_summary(levels: Dictionary, selected: StringName) -> String:
	var id := selected
	if id == &"all":
		id = &""
		var best := 0
		# Registry order breaks ties deterministically.
		for candidate: StringName in Skills.DEFINITIONS:
			var level: int = levels.get(candidate, 0)
			if level > best:
				best = level
				id = candidate
	var definition := Skills.definition(id)
	if definition == null:
		return tr("Brak biegłości")
	return "%s %d/100" % [tr(definition.name_key), levels.get(id, 0)]


func _build_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for entry in model.catalog(_value(category_filter)):
		var row := _row([tr(entry.name), _stock_text(entry.cost)], entry.id)
		row["category"] = entry.category
		rows.append(row)
	return rows


# The category is presentation only. Only leaf items carry building IDs.
func _remember_build_group(item: TreeItem) -> void:
	if mode == &"build" and item != null and item.get_metadata(0) == null:
		var category: Variant = item.get_metadata(1)
		if category != null:
			_build_expanded[StringName(category)] = not item.collapsed
			_update_build_button()


func _render_build_groups(root: TreeItem, rows: Array[Dictionary], previous: Variant) -> void:
	var chosen := _value(category_filter)
	for category in BUILD_CATEGORY_ORDER:
		var children := rows.filter(func(row: Dictionary) -> bool: return row.category == category)
		if children.is_empty():
			continue
		var header := table.create_item(root)
		header.set_text(0, "%s (%d)" % [tr(CATEGORY_NAMES[category]), children.size()])
		header.set_metadata(1, category)
		header.set_custom_color(0, Color("ffda91"))
		header.set_selectable(0, false)
		header.set_selectable(1, false)
		for row in children:
			var item := table.create_item(header)
			item.set_metadata(0, row.id)
			for col in row.cells.size():
				item.set_text(col, row.cells[col])
				item.set_tooltip_text(col, row.cells[col])
			if previous != null and row.id == previous and bool(_build_expanded.get(category, chosen != &"all")):
				item.select(0)
		header.collapsed = not bool(_build_expanded.get(category, chosen != &"all"))


func _goods_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var category := _value(category_filter)
	var query := search_filter.text.strip_edges().to_lower()
	var sort := _value(sort_filter)
	var goods := model.goods()
	goods.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if sort == &"amount_desc" or sort == &"amount_asc":
			if a.amount != b.amount:
				return a.amount > b.amount if sort == &"amount_desc" else a.amount < b.amount
		var left := _item(a.id).to_lower()
		var right := _item(b.id).to_lower()
		if left == right:
			return String(a.id) < String(b.id)
		return left > right if sort == &"name_desc" else left < right)
	for entry in goods:
		if category != &"all" and entry.category != category or (not query.is_empty() and not _item(entry.id).to_lower().contains(query)):
			continue
		rows.append(_row([_item(entry.id), tr(CATEGORY_NAMES.get(entry.category, String(entry.category))), str(entry.amount)], entry.id))
	return rows


func _store_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for entry in model.stores():
		var label := tr("Magazyn startowy") if not entry.site else "%s #%d" % [_building(entry.kind), entry.site]
		var fill := "%.0f%% (%d/%d)" % [entry.fill, entry.used, entry.capacity] if entry.fill >= 0 else "—"
		var stocks: Dictionary = entry.stocks
		if stocks.is_empty():
			rows.append(_row([label, fill, str(entry.reserved), tr("Pusto"), "0"]))
		else:
			var ids := stocks.keys()
			ids.sort()
			for id in ids:
				rows.append(_row([label, fill, str(entry.reserved), _item(id), str(stocks[id])]))
	return rows


func _production_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for entry in model.production():
		var statuses := PackedStringArray()
		for reason: StringName in entry.statuses:
			statuses.append(tr(STATUS_NAMES.get(reason, String(reason))))
		var incoming: Dictionary = entry.input.get("stocks", {})
		var outgoing: Dictionary = entry.output.get("stocks", {})
		rows.append(_row(["%s #%d" % [_building(entry.kind), entry.id], _stock_text(incoming), _stock_text(outgoing), "; ".join(statuses)], entry.id))
	return rows


func _refresh(force := false) -> void:
	if mode.is_empty():
		return
	var rows: Array[Dictionary] = []
	match mode:
		&"population": rows = _population_rows()
		&"party":
			rows = _party_rows()
			var count := selection.party_ids().size()
			notice.text = tr("Członkowie: %d · Kliknij imię, aby przejść do postaci. Zaznaczenie nie zmienia profesji.") % count
			if count == 0 and party_tab == 0:
				notice.text += "\n" + tr("Dodaj obywateli w zakładce Obywatele.")
			select_party_button.disabled = count == 0
		&"build": rows = _build_rows()
		&"goods":
			match goods_tab:
				0: rows = _goods_rows()
				1: rows = _store_rows()
				2: rows = _production_rows()
	if not force and rows == _last_rows:
		return
	_last_rows = rows
	var selected := table.get_selected()
	var previous: Variant = selected.get_metadata(0) if selected != null else null
	table.clear()
	var root := table.create_item()
	if mode == &"build":
		_render_build_groups(root, rows, previous)
		_update_build_button()
		return
	for row in rows:
		var item := table.create_item(root)
		item.set_metadata(0, row.id)
		for col in row.cells.size():
			item.set_text(col, row.cells[col])
			item.set_tooltip_text(col, row.cells[col])
		if mode == &"party":
			item.set_cell_mode(PARTY_CHECK_COLUMN, TreeItem.CELL_MODE_CHECK)
			item.set_checked(PARTY_CHECK_COLUMN, bool(row.member))
			item.set_editable(PARTY_CHECK_COLUMN, true)
			item.set_tooltip_text(PARTY_CHECK_COLUMN, tr("Zmień członkostwo bez zmiany zawodu"))
		if previous != null and row.id == previous:
			item.select(0)
	_update_build_button()


func _selected_build_id() -> StringName:
	if mode != &"build":
		return &""
	var item := table.get_selected()
	if item == null or item.get_metadata(0) == null or item.get_parent() == null or item.get_parent().collapsed:
		return &""
	var id := StringName(item.get_metadata(0))
	return id if Model.Buildings.DEFINITIONS.has(id) else &""


func _update_build_button() -> void:
	build_button.disabled = _selected_build_id().is_empty()


func _activate_row() -> void:
	var item := table.get_selected()
	if item == null:
		return
	if mode == &"build":
		var id := _selected_build_id()
		if not id.is_empty() and plans.begin_placement(id):
			_close()
	elif mode == &"population":
		if selection.focus_worker(int(item.get_metadata(0))):
			_close()


func _process(delta: float) -> void:
	if not window.visible:
		return
	_refresh_elapsed += delta
	if _refresh_elapsed >= 0.25:
		_refresh_elapsed = 0.0
		_refresh()
