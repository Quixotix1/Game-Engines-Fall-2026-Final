class_name TopDownController2D

extends CharacterBody2D

@export_category("Speed")
@export_range(0.0, INT32_MAX, 0.01, "hide_control") var speed: float
@export_range(0.0, INT32_MAX, 0.01, "hide_control") var acceleration: float

@export_category("Rotation")
@export_range(0.0, INT32_MAX, 0.01, "hide_control") var rotation_speed: float
@export_range(0.0, INT32_MAX, 0.01, "hide_control") var rotation_acceleration: float

var target_velocity: Vector2 = Vector2.ZERO
var target_rotation_velocity: float = 0

var rotation_velocity: float = 0

const MOTION: Dictionary = {
	"UP" : Vector2.UP, # (0, -1)
	"UP-LEFT": Vector2(-1, -1),
	"LEFT" : Vector2.LEFT, # (-1, 0)
	"DOWN-LEFT" : Vector2(-1, 1),
	"DOWN" : Vector2.DOWN,
	"DOWN-RIGHT" : Vector2(1, 1),
	"RIGHT" : Vector2.RIGHT,
	"UP-RIGHT" : Vector2(1, -1)
}

func _physics_process(delta: float) -> void:
	update_controller(delta)

func update_controller(delta: float) -> void: # This should always be invoked in the child's _physics_process
	velocity = velocity.move_toward(target_velocity, acceleration * delta)
	rotation_velocity = move_toward(rotation_velocity, target_rotation_velocity, rotation_acceleration * delta)
	rotation = fposmod(rotation + rotation_velocity, 2 * PI) # avoids accumulated floating-point error
	
	move_and_slide()
	
	target_velocity = Vector2.ZERO # Reset for next frame
	target_rotation_velocity = 0

func move_controller(direction: Vector2):
	var rotated_direction = direction.rotated(rotation)
	target_velocity = rotated_direction.normalized() * speed

func rotate_controller(direction: float): # Left: -1, Right: 1
	if direction != 0:
		direction = direction / abs(direction)
	target_rotation_velocity = rotation_speed * direction
