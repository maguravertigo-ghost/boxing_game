## Rotate Head to target marker
class_name Head_solver_class
extends Node2D

@export var target: Node2D  # Target_Head (маркер)

# === Ограничения ===
@export var MIN_angle: float = deg_to_rad(-80.0)
@export var MAX_angle: float = deg_to_rad(18.0)
@export var radius: float = 200.0  # Фиксированный радиус

var drag_marker: Drag_Marker_class
var old_target_pos: Vector2

func _ready() -> void:
	# Находим Drag_Marker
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
	if not target:
		return
	
	if old_target_pos != target.global_position:
		update_rotation()
		old_target_pos = target.global_position
		queue_redraw()

func on_marker_moved(_new_pos: Vector2) -> void:
	update_rotation()
	queue_redraw()

func update_rotation() -> void:
	if not target:
		return
	
	var to_target: Vector2 = target.global_position - global_position
	
	if to_target.length() < 0.001:
		to_target = Vector2.UP
	
	var angle: float = clampf(to_target.angle(), MIN_angle, MAX_angle)
	rotation = angle

# === НОВЫЙ МЕТОД: передвинуть маркер на угол ===
func move_marker_to_angle(angle_deg: float) -> void:
	if not target:
		return
	
	# Переводим в радианы
	var angle_rad: float = deg_to_rad(angle_deg)
	
	# Ограничиваем угол
	angle_rad = clampf(angle_rad, MIN_angle, MAX_angle)
	
	# Вычисляем позицию маркера на окружности
	var marker_pos: Vector2 = global_position + Vector2.RIGHT.rotated(angle_rad) * radius
	
	# Обновляем позицию маркера
	target.global_position = marker_pos
	
	# Обновляем поворот головы
	rotation = angle_rad
	
	# Обновляем Drag_Marker (панель)
	if drag_marker:
		drag_marker.global_position = marker_pos - drag_marker.size / 2
	
	queue_redraw()

func _draw() -> void:
	if G.Debug_flag:
		#if not target:
			#return
		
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
