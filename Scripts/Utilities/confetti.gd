extends AnimatedSprite2D

func _process(delta: float) -> void:
	if get_tree().get_first_node_in_group("enemy") == null:
		play_confetti()

func play_confetti() -> void:
	await get_tree().create_timer(1.0).timeout
	visible = true
	play()


func _on_animation_finished() -> void:
	stop()
