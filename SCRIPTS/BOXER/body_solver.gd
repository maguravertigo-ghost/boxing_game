## Rotate Body to target marker (для поворота тела)
class_name Body_solver_class
extends Node2D

@export var target: Node2D  # Target_Body (маркер)
@export var body_link: Node2D  # Ссылка на тело, которое нужно поворачивать

# === Ограничения (В РАДИАНАХ) ===
@export var MIN_angle: float = deg_to_rad(-45.0)
@export var MAX_angle: float = deg_to_rad(45.0)
@export var radius: float = 150.0

var drag_marker: Drag_Marker_class
var old_target_pos: Vector2
var is_moving_marker: bool = false  # Флаг, чтобы не обновлять маркер дважды

func _ready() -> void:
	if not body_link:
		body_link = self
	
	if target:
		for child in target.get_children():
			if child is Drag_Marker_class:
				drag_marker = child
				drag_marker.min_radius = radius
				drag_marker.max_radius = radius
				drag_marker.limit_angle = true
				drag_marker.min_angle = rad_to_deg(MIN_angle)
				drag_marker.max_angle = rad_to_deg(MAX_angle)
				drag_marker.solver = self
				break
	
	old_target_pos = target.global_position if target else Vector2.ZERO

func _process(_delta: float) -> void:
	if not target or not body_link:
		return
	
	# Проверяем, изменилась ли позиция маркера
	if old_target_pos != target.global_position:
		# Если маркер двигается через Drag_Marker - просто обновляем поворот
		if not is_moving_marker:
			update_rotation()
		old_target_pos = target.global_position
		queue_redraw()

func on_marker_moved(_new_pos: Vector2) -> void:
	# Вызывается из Drag_Marker при перетаскивании
	update_rotation()
	old_target_pos = target.global_position
	queue_redraw()

func update_rotation() -> void:
	if not target or not body_link:
		return
	
	var to_target: Vector2 = target.global_position - global_position
	
	if to_target.length() < 0.001:
		to_target = Vector2.UP
	
	var angle: float = clampf(to_target.angle(), MIN_angle, MAX_angle)
	body_link.rotation = angle

# === МЕТОД: передвинуть маркер на угол (ПРИНИМАЕТ РАДИАНЫ) ===
func move_marker_to_angle(angle_rad: float) -> void:
	if not target:
		return
	
	is_moving_marker = true  # Блокируем _process от обновления
	
	# Ограничиваем угол
	angle_rad = clampf(angle_rad, MIN_angle, MAX_angle)
	
	# Вычисляем позицию маркера на окружности
	var marker_pos: Vector2 = global_position + Vector2.RIGHT.rotated(angle_rad) * radius
	
	# Обновляем позицию маркера
	target.global_position = marker_pos
	old_target_pos = marker_pos
	
	# Обновляем поворот тела
	if body_link:
		body_link.rotation = angle_rad
	
	# Обновляем Drag_Marker (панель)
	if drag_marker:
		drag_marker.global_position = marker_pos - drag_marker.size / 2
	
	is_moving_marker = false  # Разблокируем _process
	
	queue_redraw()

func _draw() -> void:
	if not G.Debug_flag:
		return
	
	if not target:
		return
	
	# Окружность (статическая)
	var old_rotation: float = rotation
	rotation = 0.0
	draw_circle(Vector2.ZERO, radius, Color.BLUE, false, 1.0)
	rotation = old_rotation
	
	# Линия к маркеру
	var target_local: Vector2 = to_local(target.global_position)
	draw_line(Vector2.ZERO, target_local, Color.LIGHT_GREEN, 2)
	
	# Красные линии ограничений (НЕ ПОВОРАЧИВАЮТСЯ)
	var inv_rotation: float = -rotation
	var min_vec: Vector2 = Vector2.RIGHT.rotated(MIN_angle + inv_rotation) * radius
	var max_vec: Vector2 = Vector2.RIGHT.rotated(MAX_angle + inv_rotation) * radius
	draw_line(Vector2.ZERO, min_vec, Color.RED, 2.0)
	draw_line(Vector2.ZERO, max_vec, Color.RED, 2.0)
	
	# Текущий угол тела (зелёная стрелка)
	if body_link:
		var current_angle: float = body_link.rotation
		var current_vec: Vector2 = Vector2.RIGHT.rotated(current_angle) * radius * 0.7
		draw_line(Vector2.ZERO, current_vec, Color.GREEN, 2.0)
