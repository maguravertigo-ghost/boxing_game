## Flying Kappa object - pseudo physics~
class_name Kappa_class
extends Sprite2D

# --- Физические параметры ---
@export var gravity: float = 900.0          # Ускорение свободного падения (пиксели/с²)
@export var friction: float = 0.998          # Трение (умножается на скорость каждый кадр)
@export var bounce_factor: float = 0.7      # Коэффициент отскока (0.7 = 70% сохранения скорости)
@export var rotation_speed_air: float = 18.0   # Скорость вращения в воздухе (рад/с)
@export var rotation_speed_ground: float = 2.0 # Скорость вращения на полу (рад/с)

# --- Границы (устанавливаются извне) ---
var l_shelf: float = 180.0   # Левая стенка
var r_shelf: float = 972.0 # Правая стенка
var y_shelf: float = 507.0 # Пол (нижняя граница)

#var Bound_Left:float = 180.0
#var Bound_Right:float = 972.0

# --- Внутренние переменные ---
var velocity: Vector2 = Vector2.ZERO
var angular_velocity: float = 0.0

# --- Состояние ---
var is_on_ground: bool = false


func _ready() -> void:
	# Начальные значения можно задать через экспорт или вручную
	scale = Vector2(1.45, 1.45)
	z_index = 2000
	z_as_relative = false
	
	G.KAPPA = self


func _process(delta: float) -> void: 
	if G.SLOW_MOTION.process_skip: return # BREAKPOINT~ skip frames~
	
	# 1. Применяем гравитацию
	velocity.y += gravity * delta
	
	# 2. Применяем трение (замедление)
	velocity *= friction
	
	# 3. Обновляем позицию
	position += velocity * delta
	
	# 4. Обновляем вращение
	if is_on_ground:
		# Если на полу — вращаемся медленно
		angular_velocity *= 0.95  # Замедляем вращение на полу
		rotation += angular_velocity * delta
	else:
		# Если в воздухе — вращаемся быстро
		rotation += angular_velocity * delta
	
	# 5. Обработка коллизий (отскок от границ)
	handle_collisions()


func handle_collisions() -> void:
	# --- Пол (нижняя граница) ---
	if position.y >= y_shelf:
		position.y = y_shelf
		velocity.y = -velocity.y * bounce_factor
		velocity.x *= 0.9  # Дополнительное замедление при ударе о пол
		
		is_on_ground = true
		
		# Если скорость совсем маленькая — останавливаем
		if velocity.length() < 10.0:
			velocity = Vector2.ZERO
			angular_velocity = 0.0
	else:
		is_on_ground = false
	
	# --- Левая стенка ---
	if position.x <= l_shelf:
		position.x = l_shelf
		velocity.x = -velocity.x * bounce_factor
		angular_velocity *= -0.5  # Меняем направление вращения при ударе о стенку
	
	# --- Правая стенка ---
	if position.x >= r_shelf:
		position.x = r_shelf
		velocity.x = -velocity.x * bounce_factor
		angular_velocity *= -0.5  # Меняем направление вращения при ударе о стенку

# --- Внешние методы ---

# Задать начальный импульс (скорость и вращение)
func launch(initial_velocity: Vector2, initial_angular: float = 0.0) -> void:
	velocity = initial_velocity
	angular_velocity = initial_angular

# Установить границы (стенки и пол)
func set_bounds(left: float, right: float, floor_y: float) -> void:
	l_shelf = left
	r_shelf = right
	y_shelf = floor_y

# Проверка, движется ли каппа (остановилась ли)
func is_moving() -> bool:
	return velocity.length() > 0.5
