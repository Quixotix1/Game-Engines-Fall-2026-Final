class_name RightState

extends EnemyState

var buffer: float = 1.0
var time_elapsed: float = 0.0

func _init(controller: Enemy) -> void:
	super._init(controller)
	EventBus.any_enemy_hits_wall.subscribe(switch_to_downward)

func update_motion(delta: float):
	time_elapsed += delta
	
	controller.move_controller(Vector2.RIGHT)
	if time_elapsed < buffer:
		return
	if controller.get_slide_collision_count() > 0:
		EventBus.any_enemy_hits_wall.emit()

func switch_to_downward():
	controller.moving_right = false
	controller.switch_state(DownwardState.new(controller))
