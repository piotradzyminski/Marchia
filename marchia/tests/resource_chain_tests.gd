extends RefCounted

const Inventory := preload("res://scripts/inventory/inventory_system.gd")
const Production := preload("res://scripts/production/production_system.gd")
const Buildings := preload("res://scripts/buildings/building_system.gd")
const Jobs := preload("res://scripts/jobs/job_system.gd")
const Skills := preload("res://scripts/content/skill_catalog.gd")

static func resource_catalog(_scene: Node) -> String:
	for id in [&"clay", &"brick", &"tile", &"ceramic", &"stone", &"stone_block", &"furniture", &"bow", &"crossbow"]:
		var present := false
		for entry in Inventory.ITEMS:
			if entry.id == id and entry.is_valid():
				present = true
		if not present:
			return "Missing resource definition: %s" % id
	for id in [&"clay_pit", &"quarry", &"brick_kiln", &"pottery", &"stonecutter", &"carpenter_shop", &"bowyer_shop", &"armorer_shop"]:
		if not Buildings.DEFINITIONS.has(id) or not Buildings.DEFINITIONS[id].is_valid():
			return "Missing building definition: %s" % id
	return ""

static func separation(_scene: Node) -> String:
	for id in [&"make_bow", &"make_crossbow", &"make_shield"]:
		var recipe = Production.RECIPES.get(id)
		if recipe == null or not recipe.is_valid() or recipe.building_tags.has(&"carpenter_shop"):
			return "Weapons assigned to carpentry or invalid recipe: %s" % id
	if Production.RECIPES[&"make_furniture"].outputs.get(&"furniture",0) != 1:
		return "Carpentry recipe must produce furniture."
	for role in [&"brickmaker", &"potter", &"stonemason", &"carpenter", &"bowyer", &"armorer"]:
		if not Jobs.PROFESSIONS.has(role):
			return "Missing profession: %s" % role
	for id in [&"brickmaking", &"pottery", &"stonecutting", &"bowmaking"]:
		if Skills.definition(id) == null:
			return "Missing skill: %s" % id
	return ""


static func producer_transport(scene: Node) -> String:
	const Setup := preload("res://tests/job_tests.gd")
	const Food := preload("res://tests/food_chain_tests.gd")
	const Storage := preload("res://tests/storage_tests.gd")
	var s := Setup._setup(scene)
	s.depot_capacity = 200
	for kind: StringName in [&"pottery", &"brick_kiln", &"stonecutter", &"carpenter_shop", &"bowyer_shop", &"armorer_shop"]:
		s.new_game()
		var site := Food._open(s, kind, 9)
		if site == null or not site.recipe_id:
			return "Missing workplace %s." % kind
		var recipe := s.production.recipe_for(site.id)
		var depot := s.world.warehouse_id
		for item in recipe.inputs:
			if s.inventory.add_stock(depot, item, recipe.inputs[item] * 3, &"import") != &"accepted":
				return "Invalid stock for %s." % kind
		var output: StringName = recipe.outputs.keys()[0]
		if s.runner.submit_assignment(1, recipe.required_job, site.id) != &"accepted":
			return "Cannot assign producer to %s." % kind
		s.runner.submit_assignment(2, &"carrier", site.id)
		Setup._advance(s, 6)
		var producer := s.world.character(1)
		if s.runner.jobs.logistics.can_serve(producer, site.id) or not s.world.character(2).active_job_id:
			return "Carrier priority failed at %s." % kind
		s.runner.submit_assignment(2, &"")
		for tick in 6500:
			s.runner.step()
			if s.inventory.get_available(depot, output) > 0:
				break
		if not s.inventory.get_available(depot, output) or not Storage._balanced(s):
			return "Self-supply or full output pickup failed at %s." % kind
	return ""
