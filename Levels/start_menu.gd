extends CanvasLayer

@export var level_to_load : PackedScene

func _on_button_pressed():
	get_tree().change_scene_to_packed(level_to_load)
