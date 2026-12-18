extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		get_parent().queue_free()
