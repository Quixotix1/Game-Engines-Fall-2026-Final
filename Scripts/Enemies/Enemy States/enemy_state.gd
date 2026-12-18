@abstract class_name EnemyState

extends RefCounted

var controller: Enemy

func _init(controller: Enemy) -> void:
	self.controller = controller

@abstract func update_motion(delta: float)
