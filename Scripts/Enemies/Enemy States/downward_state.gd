class_name DownwardState

extends EnemyState

var time_elapsed: float = 0.0

func update_motion(delta: float):
	controller.move_controller(Vector2.DOWN)
	time_elapsed += delta
	if time_elapsed > controller.move_down_time:
		switch_to_horizontal()

func switch_to_horizontal():
	if controller.moving_right:
		controller.switch_state(RightState.new(controller))
	else:
		controller.switch_state(LeftState.new(controller))
