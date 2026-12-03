extends CanvasLayer

@export var level_to_load : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.
	await get_tree().create_timer(3).timeout
	get_tree().change_scene_to_packed(level_to_load)
