class_name CharacterDef
extends Resource

@export_range(1, 20) var strength := 10
@export_range(1, 100) var backpack_capacity := 5

@export_range(1, 10000) var meal_minutes := 1440
@export_range(1, 10000) var awake_minutes := 960
@export_range(1, 1000) var rest_minutes := 60
@export_range(1, 100) var hungry_efficiency := 75
