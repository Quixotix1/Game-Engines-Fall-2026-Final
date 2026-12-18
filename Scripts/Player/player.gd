extends TopDownController2D

@export var bullet_pool: FactoryPool

var health_component: HealthComponent

func _ready() -> void:
	bullet_pool.object = preload(Constants.SCENE_PATHS.player_bullet)
	
	health_component = HealthComponent.new()
	health_component.set_max_health(1, true)
	health_component.dead.connect(_die)

func _process(delta: float) -> void:
	move_controller(Vector2(Input.get_axis("left", "right"), 0))
	if Input.is_action_just_pressed("x"):
		var bullet = bullet_pool.pull_from_pool()
		bullet.position = self.position
	

func _die() -> void:
	queue_free()
