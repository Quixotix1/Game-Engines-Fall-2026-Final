extends Area2D

@export var velocity: float = 1.0

var bullet_area_entered: Observer

func _ready() -> void:
	bullet_area_entered = Observer.new()
	bullet_area_entered.subscribe(_on_collision_entered)

func _physics_process(delta: float) -> void:
	global_position += velocity * Vector2.UP
	
	if has_overlapping_bodies():
		bullet_area_entered.emit(get_overlapping_bodies())
	if has_overlapping_areas():
		bullet_area_entered.emit(get_overlapping_areas())

func _on_collision_entered(bodies: Array[Node2D]):
	for body in bodies:
		if "health_component" in body:
			body.health_component.take_damage(1)
			if body.is_in_group("enemy"):
				EventBus.enemy_dies.emit()
	queue_free()
