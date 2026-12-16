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
