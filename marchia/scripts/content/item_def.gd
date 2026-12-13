class_name ItemDef
extends Resource

const SLOTS := [&"main_hand", &"off_hand", &"head", &"torso", &"utility"]

@export var id: StringName
@export var name_key: StringName
@export var category: StringName
@export var weight_units: int
@export var stack_limit: int
@export var equipment_slot: StringName
@export var two_handed := false
@export var tags: PackedStringArray


func is_valid() -> bool:
	var valid_slot := (category == &"equipment" and equipment_slot in SLOTS) \
		or (category == &"material" and equipment_slot.is_empty())
	return not id.is_empty() and not name_key.is_empty() and not category.is_empty() \
		and weight_units > 0 and stack_limit > 0 and valid_slot \
		and (not two_handed or equipment_slot == &"main_hand")
