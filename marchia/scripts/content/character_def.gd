class_name CharacterDef
extends Resource

@export_range(1, 20) var strength := 10
@export_range(1, 20) var dexterity := 10
@export_range(1, 20) var constitution := 10
@export_range(1, 20) var perception := 10
@export_range(1, 20) var intelligence := 10
@export_range(1, 20) var charisma := 10
@export_range(1, 20) var willpower := 10
@export_range(1, 20) var agility := 10

# Prototype balance. All default attributes are neutral at 10.
@export_range(1, 10000) var base_health := 100
@export_range(0, 100) var health_per_constitution := 5
@export_range(0.0, 0.1, 0.001) var movement_per_agility := 0.025
@export_range(0.0, 0.1, 0.001) var work_per_dexterity := 0.02
@export var male_names := PackedStringArray(["Aldred", "Oswin", "Edwin", "Leofric", "Eadric", "Godric", "Cenric", "Beorn"])
@export var female_names := PackedStringArray(["Aelfwyn", "Eadgyth", "Wynflaed", "Aethelflaed", "Leofrun", "Eadburh", "Godgifu", "Wulfwyn"])
@export_range(1, 100) var backpack_capacity := 5
# Initial adult age only; aging is a later system.
@export_range(1, 120) var min_initial_age := 18
@export_range(1, 120) var max_initial_age := 50

@export_range(1, 10000) var meal_minutes := 1440
# Provisional: one drink per world day, independent of food.
@export_range(1, 10000) var drink_minutes := 1440
@export_range(1, 10000) var awake_minutes := 960
@export_range(1, 1000) var rest_minutes := 60
# During rest, refill each provision need below this percentage (0 = only empty needs).
@export_range(0, 100) var home_topup_percent := 50
@export_range(1, 100) var hungry_efficiency := 75


# A private RNG avoids changing the simulation's existing random sequence.
# Identical entity IDs give repeatable starting ages for reproducible fixtures.
func age_for(id: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = id
	return rng.randi_range(mini(min_initial_age, max_initial_age), maxi(min_initial_age, max_initial_age))


func max_health_for(value: int) -> int:
	return maxi(1, base_health + (clampi(value, 1, 20) - 10) * health_per_constitution)


func movement_multiplier(value: int) -> float:
	return 1.0 + (clampi(value, 1, 20) - 10) * movement_per_agility


func manual_work_multiplier(value: int, weight: float) -> float:
	return 1.0 + (clampi(value, 1, 20) - 10) * work_per_dexterity * clampf(weight, 0.0, 1.0)


func valid_name(value: String) -> bool:
	return not value.is_empty() and value.length() <= 40 and not value.contains("[") \
		and not value.contains("]") and not value.contains("\n") and not value.contains("\r") \
		and not value.contains("\t")


func name_for(id: int, female: bool) -> String:
	var pool := female_names if female else male_names
	if not pool.is_empty():
		var candidate := pool[posmod(id - 1, pool.size())].strip_edges()
		if valid_name(candidate):
			return candidate
	return tr("Mieszkaniec %d") % id
