extends RefCounted

const Session := preload("res://scripts/core/game_session.gd")
const Skills := Session.State.Skills
const Model := preload("res://scripts/presentation/city_management_model.gd")
const WorkPanel := preload("res://scripts/presentation/character_work_panel.gd")
const Buttons := preload("res://tests/squad_panel_tests.gd")


static func definitions(_scene: Node) -> String:
	var required := [&"construction", &"hauling", &"woodcutting", &"farming", &"milling", &"baking",
		&"mining", &"blacksmithing", &"carpentry", &"charcoal_burning", &"smelting", &"armorsmithing",
		&"brickmaking", &"pottery", &"stonecutting", &"bowmaking"]
	if Skills.DEFINITIONS.size() != required.size() or not Skills.DEFINITIONS.has_all(required) or Skills.definition(&"unknown") != null:
		return "Invalid skill registry."
	for id: StringName in Skills.DEFINITIONS:
		var definition := Skills.definition(id)
		if definition == null or definition.level_for(0) != 0 or definition.level_for(definition.max_xp()) != 100:
			return "Invalid skill definition: %s" % id
		# Every target level, including both sides of each tier boundary.
		var expected := 0
		for level in range(1, 101):
			var cost := 100 if level == 1 else 1000 if level <= 10 else 2500 if level <= 25 else 5000 if level <= 50 else 10000 if level <= 75 else 15000 if level <= 95 else 25000
			expected += cost
			if definition.xp_for_level(level) != expected or definition.level_for(expected - 1) != level - 1 \
					or definition.level_for(expected) != level or definition.progress_for(expected - 1) != cost - 1 \
					or definition.progress_for(expected) != 0:
				return "Wrong cumulative XP threshold for %s level %d." % [id, level]
		if definition.max_xp() != expected or definition.level_for(expected + 1) != 100 \
				or definition.progress_for(expected + 1) != 0 or definition.level_for(-1) != 0 \
				or definition.xp_for_level(0) != 0:
			return "XP bounds are incorrect for %s." % id
	if Skills.definition(&"blacksmithing") == Skills.definition(&"armorsmithing"):
		return "Smithing and armorsmithing are not independent."
	return ""


static func experience(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var unit := s.world.character(1)
	var service := s.characters
	var skill := &"construction"
	var def := Skills.definition(skill)
	var first_level := def.xp_for_level(1)
	if unit.skill_level(skill) != 0 or not unit.skill_xp.is_empty() or unit.general_xp != 0:
		return "New character has unearned XP."
	for amount in [1, first_level - 2]:
		if service.add_skill_xp(unit.id, skill, amount) != amount:
			return "Fractional XP lost."
	if unit.skill_level(skill) != 0 or unit.skill_experience(skill) != first_level - 1:
		return "Incorrect threshold below first level."
	if service.add_skill_xp(unit.id, skill, 1) != 1 or unit.skill_level(skill) != 1:
		return "XP threshold did not raise proficiency."
	if service.add_skill_xp(unit.id, &"unknown", 1) or service.add_skill_xp(unit.id, skill, -1) \
			or service.add_skill_xp(999999, skill, 1) or unit.skill_level(&"hauling") != 0:
		return "Invalid award accepted or unrelated skill changed."
	if service.add_skill_xp(unit.id, skill, def.max_xp()) != def.max_xp() - first_level \
			or unit.skill_level(skill) != 100 or service.add_skill_xp(unit.id, skill, 1):
		return "Level cap or overflow handling failed."
	if service.add_skill_xp(unit.id, &"blacksmithing", 10000) != 10000 or unit.skill_level(&"armorsmithing") != 0:
		return "Smithing trained armorsmithing."
	s.characters.damage(unit.id, unit.health)
	if service.add_skill_xp(unit.id, &"hauling", 1) or unit.skill_level(skill) != 100:
		return "Dead unit gained XP or lost stored history."
	return ""


static func persistence(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var unit := s.world.character(1)
	var learned := Skills.definition(&"woodcutting").xp_for_level(12) + 1
	s.characters.add_skill_xp(1, &"woodcutting", learned)
	if s.runner.submit_assignment(1, &"carrier") != &"accepted":
		return "Cannot change profession."
	for tick in 60:
		s.runner.step()
	if unit.profession_id != &"carrier" or unit.skill_level(&"woodcutting") != 12 \
			or unit.skill_experience(&"woodcutting") != learned or unit.skill_level(&"hauling") != 0:
		return "Changing profession reset training or generated XP."
	if not s.world.character(2).skill_xp.is_empty():
		return "Character skill maps share mutable state."
	s.new_game()
	if not s.world.character(1).skill_xp.is_empty() or s.world.character(1).general_xp != 0:
		return "Skill state leaked into a new session."
	return ""


static func filters(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var model := Model.new(s)
	var total := model.residents().size()
	if total < 2 or not model.residents(&"all", &"all", &"farming").is_empty():
		return "Untrained residents matched positive minimum."
	var farming := Skills.definition(&"farming")
	s.characters.add_skill_xp(1, &"farming", farming.xp_for_level(50))
	s.characters.add_skill_xp(2, &"farming", farming.xp_for_level(10))
	var rows := model.residents(&"all", &"homeless", &"farming", 50)
	if rows.size() != 1 or rows[0].id != 1 or rows[0].skills.get(&"farming", 0) != 50:
		return "Combined housing and proficiency filter failed."
	rows[0].skills[&"farming"] = 0
	if s.world.character(1).skill_level(&"farming") != 50 or model.residents(&"all", &"all", &"farming", 0).size() != total:
		return "Projection writes into state or level-zero filter failed."
	if not model.residents(&"all", &"all", &"not_a_skill", 0).is_empty():
		return "Unknown skill filter accepted."
	if not model.residents(&"farmer", &"all", &"farming", 1).is_empty():
		return "Skill was conflated with profession."
	return ""


static func hud(scene: Node) -> String:
	var s: Session = scene.get_node("GameSession")
	s.set_physics_process(false)
	var panel: WorkPanel = scene.get_node("HUD/WorkPanel")
	var tree := scene.get_tree()
	await tree.process_frame
	await tree.process_frame
	panel.selection.inspect_worker(1)
	s.characters.add_skill_xp(1, &"baking", Skills.definition(&"baking").xp_for_level(25) + 3450)
	s.characters.add_skill_xp(1, &"blacksmithing", Skills.definition(&"blacksmithing").xp_for_level(56))
	s.characters.add_skill_xp(1, &"construction", Skills.definition(&"construction").xp_for_level(32))
	s.characters.add_skill_xp(1, &"armorsmithing", Skills.definition(&"armorsmithing").xp_for_level(1) - 1)
	await tree.process_frame
	await tree.process_frame
	Buttons._click(panel._unit_tabs.get_child(2) as Button)
	await tree.process_frame
	await tree.process_frame
	if panel._unit_tab != 2 or not panel._skills_list.is_visible_in_tree() or panel._details.visible \
			or panel._skills_list.text != "56 - Kowalstwo\n32 - Budownictwo\n25 - Piekarstwo":
		return "Skill HUD must show only positive levels, in value-descending order."
	Buttons._click(panel._sort_level)
	await tree.process_frame
	await tree.process_frame
	if panel._skills_list.text != "25 - Piekarstwo\n32 - Budownictwo\n56 - Kowalstwo":
		return "Ascending skill-value sort failed."
	Buttons._click(panel._sort_alpha)
	await tree.process_frame
	await tree.process_frame
	if panel._skills_list.text != "32 - Budownictwo\n56 - Kowalstwo\n25 - Piekarstwo":
		return "Alphabetical skill sort failed."
	Buttons._click(panel._sort_alpha)
	await tree.process_frame
	await tree.process_frame
	if panel._skills_list.text != "25 - Piekarstwo\n56 - Kowalstwo\n32 - Budownictwo":
		return "Reverse alphabetical skill sort failed."
	panel.selection.inspect_worker(2)
	await tree.process_frame
	await tree.process_frame
	if not panel._skills_list.text.is_empty() or not panel._sort_descending or panel._sort_by_level:
		return "Untrained skills are visible or sort state was lost."
	if not s.world.pending_commands.is_empty():
		return "Read-only skill HUD issued world commands."
	return ""
