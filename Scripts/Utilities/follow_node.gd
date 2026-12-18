extends Node2D

@export var target: Node2D

func _process(delta: float) -> void:
	if not target:
		return
	global_position = target.global_position
	global_rotation = target.global_rotation
