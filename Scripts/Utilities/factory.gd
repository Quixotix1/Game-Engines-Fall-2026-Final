extends Node

func clear_spawner() -> void:
	for child in get_children():
		child.queue_free()

func spawn_scene(object_identifier: String, position: Vector3, rotation: Vector3, _parent := self):
	var new_scene = load(object_identifier).instantiate()
	new_scene.position = position
	new_scene.rotation = rotation

	_parent.add_child(new_scene)
