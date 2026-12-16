extends RefCounted

const Jobs := preload("res://tests/job_tests.gd")
const Model := preload("res://scripts/presentation/city_management_model.gd")
const Plans := preload("res://scenes/debug/building_plans.gd")
const Storage := preload("res://tests/storage_tests.gd")
const Session := Jobs.Session
const State := Session.State


static func age_and_categories(scene: Node) -> String:
	var s := Jobs._setup(scene)
	s.set_physics_process(false)
	var female_id := s.create_character(Vector2(5.5, 9.5), State.PLAYER_ID, true, "Eadgyth")
	if not female_id:
		return "Cannot create a female citizen."
	var female := s.world.character(female_id)
	var male := s.world.character(1)
	if female.character_name != "Eadgyth" or not female.display_name().ends_with("♀") \
			or not male.display_name().ends_with("♂") or female.display_name() != "Eadgyth, %d ♀" % female.age_years:
		return "Incorrect identity display or name mutated."
	var model := Model.new(s)
	var groups: Array[StringName] = [&"18_25", &"26_35", &"36_50"]
	var count := 0
	for group in groups:
		for row in model.residents(&"all", &"all", &"all", 0, group):
			var unit := s.world.character(int(row.id))
			if row.age != unit.age_years or row.display_name != unit.display_name() \
					or not Model._age_matches(unit.age_years, group):
				return "Age filter or projection is not grounded in the citizen's data."
			count += 1
	if count != 3 or not model.residents(&"all", &"all", &"all", 0, &"under18").is_empty() \
			or not model.residents(&"all", &"all", &"all", 0, &"51_plus").is_empty():
		return "Adult starting ages were not partitioned into disjoint age groups."
	if not Model._age_matches(18, &"18_25") or not Model._age_matches(25, &"18_25") \
			or Model._age_matches(26, &"18_25") or not Model._age_matches(35, &"26_35") \
			or not Model._age_matches(36, &"36_50") or not Model._age_matches(50, &"36_50"):
		return "Age band boundaries are incorrect."
	var age := male.age_years
	if not s.characters.rename(male.id, "Oswin") or male.age_years != age:
		return "Renaming unexpectedly changed age."
	Jobs._advance(s, 60)
	if male.age_years != age or age != State.RESIDENT.age_for(male.id):
		return "Age changed during gameplay or starting ages are not reproducible."
	var expected := {
		&"housing": [&"hut"], &"food": [&"field", &"mill", &"bakery"],
		&"resources": [&"logging_camp", &"mine", &"clay_pit", &"quarry"],
		&"industry": [&"smelter", &"sawmill", &"charcoal_kiln", &"forge", &"brick_kiln", &"pottery",
			&"stonecutter", &"carpenter_shop", &"bowyer_shop", &"armorer_shop"],
		&"storage": [&"warehouse", &"granary"], &"infrastructure": [&"well"],
	}
	var seen := {}
	for category: StringName in expected:
		var rows := model.catalog(category)
		if rows.size() != expected[category].size():
			return "Incorrect number of buildings in category %s." % category
		for row in rows:
			if not expected[category].has(row.id) or seen.has(row.id) \
					or row.cost != Model.Buildings.DEFINITIONS[row.id].construction_cost:
				return "Missing, repeated or altered building in the catalog."
			seen[row.id] = true
	return "" if seen.size() == Model.Buildings.DEFINITIONS.size() and Storage._balanced(s) else "Catalog or inventory changed."


# Directly exercise the planning input handler, using the real camera projection.
# Existing sandbox and plan_controls tests exercise complete viewport routing.
static func _click_plan(plans: Plans, cell: Vector2i, shift: bool) -> void:
	var point := plans.session.navigation.cell_to_world(cell)
	var event := InputEventMouseButton.new()
	event.position = plans.camera.unproject_position(Vector3(point.x, 0.0, point.y))
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.shift_pressed = shift
	plans._unhandled_input(event)


static func _next_plan(plans: Plans) -> Vector2i:
	var size := plans.session.map_bounds.size
	for y in range(2, size.y - 2):
		for x in range(3, size.x - 3):
			plans.cell = Vector2i(x, y)
			if plans._preview_with_pending().result == &"accepted":
				return plans.cell
	return Vector2i(-1, -1)


static func multi_placement(scene: Node) -> String:
	var plans: Plans = scene.get_node("HUD/Plans")
	var s := plans.session
	s.set_physics_process(false)
	s.runner.set_speed(0)
	var tick := s.world.tick
	if not plans.begin_placement(&"hut"):
		return "Cannot begin normal sandbox construction."
	plans.turns = 1
	var first := _next_plan(plans)
	if first.x < 0:
		return "No available construction site."
	_click_plan(plans, first, true)
	if not plans.active or plans.kind != &"hut" or plans.turns != 1 or s.world.pending_commands.size() != 1:
		return "Shift did not preserve the building and rotation in pause."
	_click_plan(plans, first, true)
	if not plans.active or s.world.pending_commands.size() != 1:
		return "Overlapping pending construction was accepted."
	var second := _next_plan(plans)
	if second.x < 0:
		return "No second valid plan."
	_click_plan(plans, second, true)
	if not plans.active or s.world.pending_commands.size() != 2 or plans.turns != 1:
		return "Second Shift plan failed."
	var third := _next_plan(plans)
	if third.x < 0:
		return "No third valid plan."
	_click_plan(plans, third, false)
	if plans.active or s.world.pending_commands.size() != 3:
		return "Normal click did not finish multiple placement."
	s.runner.step()
	if s.world.tick != tick or not s.world.buildings.is_empty():
		return "Planning bypassed pause."
	s.runner.set_speed(1)
	s.runner.step()
	if s.world.buildings.size() != 3 or not s.world.pending_commands.is_empty():
		return "Valid queued plans did not commit exactly once."
	for site in s.world.buildings.values():
		if site.def_id != &"hut" or site.rotation != 1 or site.cell not in [first, second, third]:
			return "Queued building type, rotation or cell was changed."
	return "" if Storage._balanced(s) else "Placement violated inventory integrity."
