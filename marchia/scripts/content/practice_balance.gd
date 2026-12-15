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
# Target levels (inclusive lower bounds) and costs relative to the skill's
# reference XP cost. At the default 100 XP reference, 1% costs 1 XP.
@export var level_cost_starts := PackedInt32Array([1, 2, 11, 26, 51, 76, 96])
@export var level_cost_rates := PackedInt32Array([1, 10, 25, 50, 100, 150, 250])


func level_costs_valid(max_level: int) -> bool:
	if level_cost_starts.is_empty() or level_cost_starts.size() != level_cost_rates.size():
		return false
	if level_cost_starts[0] != 1:
		return false
	var previous_start := 0
	var previous_rate := 0
	for index in level_cost_starts.size():
		var start: int = level_cost_starts[index]
		var rate: int = level_cost_rates[index]
		if start <= previous_start or start > max_level or rate <= 0 or rate > 1000 or rate < previous_rate:
			return false
		previous_start = start
		previous_rate = rate
	return true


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
