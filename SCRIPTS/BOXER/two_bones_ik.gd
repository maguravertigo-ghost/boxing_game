## Arm motion~ (без ограничений)
class_name Two_Bones_class
extends Node2D

@export var target: Node2D
var old_target_pos: Vector2

# Ссылки на узлы
@export var shoulder_sprite: Sprite2D
@export var forearm_node: Node2D
@export var tip_marker: Marker2D

# Длины костей
var length_a: float = 0.0
var length_b: float = 0.0

var _updating_from_ik: bool = false

func _ready():
	length_a = shoulder_sprite.global_position.distance_to(forearm_node.global_position)
	length_b = forearm_node.global_position.distance_to(tip_marker.global_position)
	
	old_target_pos = target.global_position
	solve_ik(target.global_position)

func _process(_delta: float) -> void:
	if not _updating_from_ik and old_target_pos != target.global_position:
		old_target_pos = target.global_position
		solve_ik(target.global_position)

func solve_ik(target_pos: Vector2) -> void:
	_updating_from_ik = true
	
	var start: Vector2 = shoulder_sprite.global_position
	var to_target: Vector2 = target_pos - start
	var dist: float = to_target.length()
	
	# === БЕЗ ОГРАНИЧЕНИЙ ===
	# Если маркер в центре — направляем вверх, чтобы избежать деления на 0
	if dist < 0.001:
		to_target = Vector2.UP * 0.001
		dist = 0.001
	
	# === ТЕОРЕМА КОСИНУСОВ ===
	var max_reach: float = length_a + length_b
	var clamped_dist: float = clamp(dist, 0.001, max_reach - 0.01)
	
	var cos_a: float = (length_a * length_a + clamped_dist * clamped_dist - length_b * length_b) / (2 * length_a * clamped_dist)
	var angle_a: float = acos(clamp(cos_a, -1.0, 1.0))
	
	var base_angle: float = to_target.angle()
	
	# Компенсация: спрайт смотрит вверх (90°)
	var relative_angle: float = base_angle - deg_to_rad(90.0)
	
	# === УГОЛ ПЛЕЧА ===
	var shoulder_angle: float = relative_angle + angle_a
	
	# === УГОЛ ЛОКТЯ ===
	var cos_b: float = (length_a * length_a + length_b * length_b - clamped_dist * clamped_dist) / (2 * length_a * length_b)
	var angle_b: float = acos(clamp(cos_b, -1.0, 1.0))
	
	var elbow_angle: float = -(PI - angle_b)
	
	# === ПРИМЕНЯЕМ ПОВОРОТЫ ===
	shoulder_sprite.rotation = shoulder_angle + deg_to_rad(90.0)
	forearm_node.rotation = elbow_angle
	
	# === КУЛАК ===
	var physics_shoulder: float = relative_angle + angle_a
	var physics_elbow: float = elbow_angle
	
	var elbow_pos: Vector2 = start + Vector2.RIGHT.rotated(physics_shoulder) * length_a
	var hand_pos: Vector2 = elbow_pos + Vector2.RIGHT.rotated(physics_shoulder + physics_elbow) * length_b
	
	tip_marker.global_position = hand_pos
	
	_updating_from_ik = false
