class_name SkillDef
extends Resource

const MAX_LEVEL := 100
const Balance := preload("res://resources/progression/practice.tres")

@export var id: StringName
@export var name_key: StringName
@export var category: StringName
# Reference cost in hundredths of an XP point, scaled by the shared level curve.
# Retain the serialized field so existing skill resources need no migration.
@export_range(1, 10000000) var xp_per_level := 10000


func is_valid() -> bool:
	return id != &"" and name_key != &"" and category != &"" \
		and xp_per_level > 0 and xp_per_level <= 10000000 and Balance.level_costs_valid(MAX_LEVEL)


func _band_end(index: int) -> int:
	return Balance.level_cost_starts[index + 1] - 1 if index + 1 < Balance.level_cost_starts.size() else MAX_LEVEL


func _band_cost(index: int) -> int:
	# Round upward only at the hundredth-XP resolution; no zero-cost levels.
	@warning_ignore("integer_division")
	return maxi(1, (xp_per_level * Balance.level_cost_rates[index] + 99) / 100)


# Cumulative earned XP needed to reach the given level, not its marginal cost.
func xp_for_level(level: int) -> int:
	if not Balance.level_costs_valid(MAX_LEVEL):
		return 0
	var target := clampi(level, 0, MAX_LEVEL)
	var total := 0
	for index in Balance.level_cost_starts.size():
		var count := mini(target, _band_end(index)) - Balance.level_cost_starts[index] + 1
		if count <= 0:
			break
		total += count * _band_cost(index)
	return total


func max_xp() -> int:
	return xp_for_level(MAX_LEVEL)


# At most seven bands for the default curve; never scan all 100 levels.
func level_for(xp: int) -> int:
	if not Balance.level_costs_valid(MAX_LEVEL):
		return 0
	var remaining := maxi(0, xp)
	var reached := 0
	for index in Balance.level_cost_starts.size():
		var count := _band_end(index) - Balance.level_cost_starts[index] + 1
		var cost := _band_cost(index)
		var band_xp := count * cost
		if remaining < band_xp:
			@warning_ignore("integer_division")
			return reached + remaining / cost
		remaining -= band_xp
		reached += count
	return reached


func progress_for(xp: int) -> int:
	var level := level_for(xp)
	return 0 if level == MAX_LEVEL else maxi(0, xp - xp_for_level(level))
