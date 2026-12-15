extends RefCounted
## Single progression component shared by CharacterSystem and the simulation's job events.
## No profession assignment, UI action or wall-clock timer grants experience.

const State := preload("res://scripts/core/world_state.gd")
const Skills := State.Skills
const Balance := preload("res://resources/progression/practice.tres")
# Fraction of one stored hundredth of an XP point. Divisible by 100 and 30,
# preserving fractional XP for construction on the 30-tick world-minute clock.
const XP_SUBUNITS := 30000
const RATE_SCALE := 10000


static func skill_for(kind: StringName, recipe_id: StringName = &"") -> StringName:
	if kind == &"construct":
		return &"construction"
	if kind == &"delivery":
		return &"hauling"
	if kind == &"produce":
		var id: StringName = Balance.recipe_skills.get(recipe_id, &"")
		return id if Skills.definition(id) != null else &""
	return &""


# Canonical write primitive for XP already earned. Retains the M4-01C API's units.
static func add_raw(unit: State.CharacterState, skill_id: StringName, earned: int) -> int:
	var definition := Skills.definition(skill_id)
	if unit == null or not unit.alive or definition == null or earned <= 0:
		return 0
	var current := unit.skill_experience(skill_id)
	var applied := mini(earned, maxi(0, definition.max_xp() - current))
	if applied > 0:
		unit.skill_xp[skill_id] = current + applied
	if unit.skill_experience(skill_id) >= definition.max_xp():
		unit.skill_xp_remainder.erase(skill_id)
	return applied


# Credit a portion of a real action, at the skill's current diminishing XP rate.
# Call only after productive progress or a transaction has been committed.
static func award(unit: State.CharacterState, skill_id: StringName, base_xp: int, portion: int = 1, total: int = 1) -> int:
	if unit == null or not unit.alive or Skills.definition(skill_id) == null or base_xp <= 0 or portion <= 0 or total <= 0:
		return 0
	var rate := Balance.xp_rate(unit.skill_level(skill_id))
	if rate <= 0:
		return 0
	@warning_ignore("integer_division")
	var scaled: int = base_xp * rate * portion * (XP_SUBUNITS / 100) / total
	scaled += unit.skill_xp_remainder.get(skill_id, 0)
	@warning_ignore("integer_division")
	var earned := scaled / XP_SUBUNITS
	var applied := add_raw(unit, skill_id, earned)
	if unit.skill_level(skill_id) < 100 and scaled % XP_SUBUNITS != 0:
		unit.skill_xp_remainder[skill_id] = scaled % XP_SUBUNITS
	else:
		unit.skill_xp_remainder.erase(skill_id)
	return applied


static func work_rate(unit: State.CharacterState, skill_id: StringName, dex_weight: float) -> int:
	# Hauling proficiency does not increase STR capacity, AGI movement, or water drawing speed.
	if skill_id == &"" or skill_id == &"hauling":
		return RATE_SCALE
	var skill_multiplier := 1.0 + unit.skill_level(skill_id) * Balance.max_skill_speed_bonus / 10000.0
	return maxi(1, roundi(RATE_SCALE * skill_multiplier * unit.manual_work_multiplier(dex_weight)))


# Apply proficiency/DEX to already hunger-adjusted effort. Preserve fractions per skill.
static func effort(unit: State.CharacterState, skill_id: StringName, dex_weight: float, ticks: int) -> int:
	if ticks <= 0 or skill_id == &"" or skill_id == &"hauling":
		return maxi(0, ticks)
	var scaled: int = ticks * work_rate(unit, skill_id, dex_weight) + unit.work_rate_remainders.get(skill_id, 0)
	var remainder := scaled % RATE_SCALE
	if remainder:
		unit.work_rate_remainders[skill_id] = remainder
	else:
		unit.work_rate_remainders.erase(skill_id)
	@warning_ignore("integer_division")
	return scaled / RATE_SCALE


# The final interval may offer more effort than remains. Allocate only actual work.
# Stable ID order and cumulative division ensure the sum equals elapsed, not team size * elapsed.
static func committed_shares(contributions: Dictionary[int, int], elapsed: int, total: int) -> Dictionary[int, int]:
	if elapsed <= 0 or total <= 0:
		return {}
	if elapsed == total:
		return contributions
	var ids := contributions.keys()
	ids.sort()
	var result: Dictionary[int, int] = {}
	var cumulative := 0
	var assigned := 0
	for id in ids:
		cumulative += contributions[id]
		@warning_ignore("integer_division")
		var target := cumulative * elapsed / total
		var share := target - assigned
		if share > 0:
			result[id] = share
		assigned = target
	return result
