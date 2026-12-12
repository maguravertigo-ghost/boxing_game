## Solve Physics for Boxer~
class_name Physics_Solver_class
extends Node

@export var Boxer_link:Rigid_Boxer_class

@export var face_DIR: int

# === ФИЗИКА ДВИЖЕНИЯ ===
@export var jump_force: float = 150.0
@export var jump_uppercut: float = 100.0
@export var dash_force: float = 300.0
@export var friction: float = 0.92
@export var air_friction: float = 0.98
@export var gravity: float = 800.0
@export var max_speed: float = 400.0

var Bound_Left:float = 180.0
var Bound_Right:float = 972.0

var velocity: Vector2 = Vector2.ZERO
var is_grounded: bool = true 

func update_physics(delta: float) -> void:
	# 1. Гравитация
	velocity.y += gravity * delta
	
	# 2. Трение
	var current_friction: float = friction if is_grounded else air_friction
	velocity.x *= current_friction
	
	# 3. Ограничение скорости
	velocity = velocity.limit_length(max_speed)
	
	# 4. Обновление позиции
	Boxer_link.position += velocity * delta
	if face_DIR > 0:
		if Boxer_link.position.x < Bound_Left:
			Boxer_link.position.x = Bound_Left
			velocity.x = abs(velocity.x)
	else:
		if Boxer_link.position.x > Bound_Right:
			Boxer_link.position.x = Bound_Right
			velocity.x = abs(velocity.x) * -1.0
	
	# 5. Проверка пола (Y = 0)
	check_floor_collision()

func solve_boxer_collision() -> void:
	if face_DIR > 0:
		if velocity.x > 0.0:
			velocity.x = 0.0
	else:
		if velocity.x < 0.0:
			velocity.x = 0.0

func check_grounded() -> void:
	# Пол на Y = 0
	is_grounded = Boxer_link.position.y >= 0 and velocity.y >= 0

func check_floor_collision() -> void:
	if Boxer_link.position.y > 0:
		Boxer_link.position.y = 0
		
		velocity.y = 0

func apply_impulse_custom(impulse: Vector2) -> void:
	velocity += impulse
	velocity = velocity.limit_length(max_speed)

func apply_dash(direction: Vector2, force: float) -> void:
	var dash_impulse: Vector2 = direction.normalized() * force
	apply_impulse_custom(dash_impulse)
