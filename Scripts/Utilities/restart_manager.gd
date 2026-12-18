extends Node

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("return"):
		get_tree().change_scene_to_file(Constants.SCENE_PATHS.main_scene)
