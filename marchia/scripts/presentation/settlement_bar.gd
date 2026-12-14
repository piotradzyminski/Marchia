extends PanelContainer

const Session := preload("res://scripts/core/game_session.gd")
const Work := preload("res://scripts/presentation/work_panel.gd")
const ITEMS := [&"plank", &"wood", &"grain", &"flour", &"bread", &"water", &"ore", &"charcoal", &"iron", &"spear"]

@onready var session: Session = $"../../GameSession"
var _labels: Dictionary[StringName, Label] = {}
var _speeds: Dictionary[int, Button] = {}
var _last_tick := -1


func _ready() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("14212cf5")
	style.border_color = Color("92764d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(7)
	add_theme_stylebox_override("panel", style)
	gui_input.connect($"../Selection".on_panel_input)
	var row := HBoxContainer.new()
	add_child(row)
	_counter(row, &"free", tr("Wolni"))
	_counter(row, &"trees", tr("Las"))
	for item: StringName in ITEMS:
		_counter(row, item, tr("Węgiel") if item == &"charcoal" else tr(Work.ITEMS[item]))
	for rate: int in [0, 1, 2, 4]:
		var button := Button.new()
		button.text = tr("Pauza") if rate == 0 else "%d×" % rate
		button.custom_minimum_size.x = 40
		button.focus_mode = Control.FOCUS_NONE
		button.toggle_mode = true
		button.gui_input.connect($"../Selection".on_panel_input)
		button.pressed.connect(_set_speed.bind(rate))
		row.add_child(button)
		_speeds[rate] = button
	session.world_reset.connect(_reset)
	_reset()


func _counter(row: HBoxContainer, key: StringName, caption: String) -> void:
	var group := HBoxContainer.new()
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	group.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(group)
	var title := Label.new()
	title.text = caption
	title.add_theme_font_size_override("font_size", 14)
	title.modulate = Color("b5cbd6")
	group.add_child(title)
	var number := Label.new()
	number.modulate = Color("ffda91")
	group.add_child(number)
	_labels[key] = number


func _reset() -> void:
	_last_tick = -1
	_process(0.0)


func _set_speed(rate: int) -> void:
	session.runner.set_speed(rate)
	_reset()


func _process(_delta: float) -> void:
	var world := session.world
	var speed := session.runner.speed()
	for rate in _speeds:
		_speeds[rate].set_pressed_no_signal(rate == speed)
		_speeds[rate].modulate = Color("ffda91") if rate == speed else Color.WHITE
	if _last_tick >= 0 and world.tick - _last_tick < 6:
		return
	_last_tick = world.tick
	var free := 0
	var total := 0
	for id in world.character_ids():
		var unit := world.character(id)
		if unit.alive and unit.owner_id == Session.State.PLAYER_ID:
			total += 1
			if not unit.assignment:
				free += 1
	_labels[&"free"].text = "%d/%d" % [free, total]
	var forest: Session.State.ResourceNodeState = world.resource_nodes.get(world.forest_id)
	_labels[&"trees"].text = str(forest.remaining if forest else 0)
	for item: StringName in ITEMS:
		var available := session.inventory.get_available(world.warehouse_id, item)
		for site in world.buildings.values():
			if session.runner.jobs.logistics.is_store(site.id) and site.owner_id == Session.State.PLAYER_ID:
				available += session.inventory.get_available(site.input_inventory_id, item)
		_labels[item].text = str(available)
