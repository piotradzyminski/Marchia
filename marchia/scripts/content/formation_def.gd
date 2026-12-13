class_name FormationDef
extends Resource

@export var id: StringName
@export var required_tag: StringName
@export var spacing := 1.0
@export var ready_ticks := 1
@export var front_arc_degrees := 90.0
@export var speed_factor := 1.0


func is_valid() -> bool:
	return id != &"" and required_tag != &"" and is_finite(spacing) and spacing > 0.6 \
		and ready_ticks > 0 and front_arc_degrees > 0.0 and front_arc_degrees <= 180.0 \
		and speed_factor > 0.0 and speed_factor <= 1.0
