extends Node

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("space"):
		Factory.clear_spawner()
		get_tree().change_scene_to_file(Constants.SCENE_PATHS.main_scene)
