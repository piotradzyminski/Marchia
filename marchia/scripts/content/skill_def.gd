class_name SkillDef
extends Resource

const MAX_LEVEL := 100

@export var id: StringName
@export var name_key: StringName
@export var category: StringName
# Hundredths of an XP point. 10000 = 100 XP per level (prototype balance).
@export_range(1, 10000000) var xp_per_level := 10000


func is_valid() -> bool:
	return id != &"" and name_key != &"" and category != &"" and xp_per_level > 0 and xp_per_level <= 10000000


func max_xp() -> int:
	return xp_per_level * MAX_LEVEL


func level_for(xp: int) -> int:
	@warning_ignore("integer_division")
	return clampi(xp, 0, max_xp()) / xp_per_level


func progress_for(xp: int) -> int:
	return 0 if xp >= max_xp() else maxi(0, xp) % xp_per_level
