extends RefCounted
## Registry of immutable skill definitions. Skill level is derived from earned XP.

const Definition := preload("res://scripts/content/skill_def.gd")
const DEFINITIONS := {
	&"construction": preload("res://resources/skills/construction.tres"),
	&"hauling": preload("res://resources/skills/hauling.tres"),
	&"woodcutting": preload("res://resources/skills/woodcutting.tres"),
	&"farming": preload("res://resources/skills/farming.tres"),
	&"milling": preload("res://resources/skills/milling.tres"),
	&"baking": preload("res://resources/skills/baking.tres"),
	&"mining": preload("res://resources/skills/mining.tres"),
	&"blacksmithing": preload("res://resources/skills/blacksmithing.tres"),
	&"carpentry": preload("res://resources/skills/carpentry.tres"),
	&"charcoal_burning": preload("res://resources/skills/charcoal_burning.tres"),
	&"smelting": preload("res://resources/skills/smelting.tres"),
	&"armorsmithing": preload("res://resources/skills/armorsmithing.tres"),
	&"brickmaking": preload("res://resources/skills/brickmaking.tres"),
	&"pottery": preload("res://resources/skills/pottery.tres"),
	&"stonecutting": preload("res://resources/skills/stonecutting.tres"),
	&"bowmaking": preload("res://resources/skills/bowmaking.tres"),
}


static func definition(id: StringName) -> Definition:
	var entry: Definition = DEFINITIONS.get(id)
	return entry if entry != null and entry.id == id and entry.is_valid() else null


static func level(id: StringName, xp: int) -> int:
	var entry := definition(id)
	return entry.level_for(xp) if entry != null else 0
