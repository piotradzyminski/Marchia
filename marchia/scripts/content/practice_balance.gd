class_name PracticeBalance
extends Resource
## XP values are hundredths of an XP point; weights and rates are percentages.

@export var recipe_skills: Dictionary[StringName, StringName] = {}
@export var recipe_xp: Dictionary[StringName, int] = {}
@export var recipe_dex_weights: Dictionary[StringName, int] = {}
@export_range(0, 100000) var delivery_xp := 25
@export_range(0, 100000) var construction_xp_per_minute := 10
@export_range(0, 100) var construction_dex_weight := 20
@export_range(0, 200) var max_skill_speed_bonus := 100
# Ascending lower bounds; each has a corresponding XP rate in percent.
@export var level_bands := PackedInt32Array([0, 10, 25, 50, 75, 95, 100])
@export var xp_rates := PackedInt32Array([200, 150, 100, 65, 30, 10, 0])


func xp_rate(level: int) -> int:
	if level_bands.size() != xp_rates.size() or level_bands.is_empty():
		return 0
	if level >= 100:
		return 0
	for index in range(level_bands.size() - 1, -1, -1):
		if level >= level_bands[index]:
			return clampi(xp_rates[index], 0, 1000)
	return 0


func dex_weight(kind: StringName, recipe_id: StringName) -> float:
	var weight: int = construction_dex_weight if kind == &"construct" else recipe_dex_weights.get(recipe_id, 0)
	return clampf(weight / 100.0, 0.0, 1.0)
