class_name BuildingDef
extends Resource

@export_range(1, 36000) var work_ticks := 150
@export_range(0, 100) var provisions_per_bed := 0
@export_range(0, 100) var beds := 0
@export_range(0, 100) var upgraded_beds := 0
@export var id: StringName
@export var name_key: StringName
@export var footprint_cells: Array[Vector2i] = []
@export var entrances: Array[Vector2i] = []
@export var construction_cost: Dictionary[StringName, int] = {}


func beds_for_level(level: int) -> int:
	return upgraded_beds if level >= 2 and upgraded_beds > 0 else beds


func is_valid() -> bool:
	if work_ticks <= 0 or id.is_empty() or name_key.is_empty() or footprint_cells.is_empty() or (entrances.is_empty() and id != &"field"):
		return false
	var seen: Dictionary[Vector2i, bool] = {}
	for cell in footprint_cells:
		if seen.has(cell):
			return false
		seen[cell] = true
	for door in entrances:
		if seen.has(door):
			return false
		seen[door] = true
		var adjacent := false
		for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if footprint_cells.has(door + offset):
				adjacent = true
		if not adjacent:
			return false
	return not construction_cost.is_empty()

@export var allowed_goods: Array[StringName] = []
@export var storage_capacity := 0
@export var upgrade_enabled := false
@export var upgraded_capacity := 0
@export var miller_slots := 0
@export var upgraded_miller_slots := 0
@export var farmer_slots := 0
