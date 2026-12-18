class_name Enemy

extends TopDownController2D

@export_range(0.0, 1.0, 0.001) var bullet_shot_chance: float
@export_range(0.0, 5.0, 0.001) var move_down_time: float

var moving_right = true

var state: EnemyState
var health_component: HealthComponent

func _ready() -> void:
	state = RightState.new(self)
	
	health_component = HealthComponent.new()
	health_component.set_max_health(1, true)
	health_component.dead.connect(_die)

func switch_state(new_state: EnemyState):
	state = new_state

func _process(delta: float) -> void:
	state.update_motion(delta)
	
	try_shoot_bullet(bullet_shot_chance * delta)

func _die() -> void:
	queue_free()

func try_shoot_bullet(chance: float):
	var roll = randf_range(0.0, 1.0)
	if roll < chance:
		Factory.spawn_scene(Constants.SCENE_PATHS.enemy_bullet, self.position, self.rotation)
