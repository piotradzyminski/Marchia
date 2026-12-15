extends "res://scripts/presentation/work_panel.gd"
## Extend the existing work panel; all building, inventory and assignment controls stay in the base.


func _ready() -> void:
	super._ready()
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


func _needs_text(unit: State.CharacterState) -> String:
	return tr("Zdrowie: %d / %d HP") % [unit.health, unit.max_health()] + "\n" + super._needs_text(unit)


func _process(delta: float) -> void:
	super._process(delta)
	if not visible or _site_id != 0 or _worker == 0:
		return
	var unit := session.world.character(_worker)
	if unit == null or not unit.alive:
		return
	if _ids.size() == 1:
		_title.text = "%s · #%d" % [unit.character_name, unit.id]
	if _unit_tab == 2:
		_details.text = _skill_text(unit)
		return
	if _unit_tab != 3:
		return
	var label := tr("Mieszkanka %d") if unit.is_female else tr("Mieszkaniec %d")
	_details.text = "%s · %s\n" % [unit.character_name, label % unit.id] \
		+ tr("Zdrowie: %d / %d HP · Udźwig: %d") % [unit.health, unit.max_health(), unit.cargo_limit()] \
		+ "\nSTR %d · DEX %d · CON %d · PER %d" % [unit.strength, unit.dexterity, unit.constitution, unit.perception] \
		+ "\nINT %d · CHA %d · WIL %d · AGI %d" % [unit.intelligence, unit.charisma, unit.willpower, unit.agility] \
		+ "\n" + tr("Tempo ruchu: %d%% · Rozkazy: %d") % [roundi(100.0 * unit.movement_multiplier()), unit.order_queue.size()]


func _skill_text(unit: State.CharacterState) -> String:
	var rows := PackedStringArray()
	for id: StringName in State.Skills.DEFINITIONS:
		var definition := State.Skills.definition(id)
		if definition == null:
			continue
		var xp := unit.skill_experience(id)
		var level := definition.level_for(xp)
		var progress := tr("Maks.") if level == definition.MAX_LEVEL else tr("%.2f / %.2f EXP") % [definition.progress_for(xp) / 100.0, definition.xp_per_level / 100.0]
		rows.append("%s: %d/100 · %s" % [tr(definition.name_key), level, progress])
	return "\n".join(rows)
