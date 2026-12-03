extends Node2D

@export var color_border : Color
@export var color : Color
@export var level_to_load : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("DoorBottom").color = color
	get_node("DoorTop").color = color
	get_node("DoorBottomBorder").color = color_border
	get_node("DoorTopBorder").color = color_border

func _on_area_2d_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().change_scene_to_packed.call_deferred(level_to_load)
