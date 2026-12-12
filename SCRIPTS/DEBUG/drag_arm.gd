## Маркер для руки (Two-Bone IK)
class_name Drag_Arm_class
extends Drag_Rotary_class

@export var shoulder: Node2D
@export var forearm: Node2D
@export var fist: Node2D

@export var length_a: float = 100.0
@export var length_b: float = 80.0
@export var bend_positive: bool = false

# for stun arms~
var STUN_forearm:Sprite2D
var stun_forearm_base_angle:float
var stun_forearm_MIN_angle:float
#var stun_forearm_offset_angle:float

var stun_force:bool = false
var stun_Koeff:float = MAX
var _Koeff_speed_MIN:float = 0.012
var _Koeff_speed_MAX:float = 0.12
var _Koeff_speed:float = _Koeff_speed_MAX

var max_reach: float = 0.0
var bend_dir: float = -1.0
var Shoulder_offset: float = deg_to_rad(-90)

func _ready() -> void:
	super._ready()
	
	is_arm = true
	
	STUN_forearm = forearm.get_child(0)
	stun_forearm_base_angle = STUN_forearm.rotation
	stun_forearm_MIN_angle = stun_forearm_base_angle - deg_to_rad(90.0)
	#prints("stun_forearm_base_angle = ",rad_to_deg(stun_forearm_base_angle))
	#prints("stun_forearm_MIN_angle = ",rad_to_deg(stun_forearm_MIN_angle))
	
	var shoulder_global: Vector2 = shoulder.global_position
	var forearm_global: Vector2 = forearm.global_position
	var fist_global: Vector2 = fist.global_position
	
	length_a = shoulder_global.distance_to(forearm_global)
	length_b = forearm_global.distance_to(fist_global)
	max_reach = length_a + length_b - 0.01
	
	bend_dir = -1.0 if bend_positive else 1.0
	
	Vector_magnitude = 115.0
	_rotate_to_angle(0.0)
	
	#prints(prefix_str, " : length_a = ", length_a)
	#prints(prefix_str, " : length_b = ", length_b)

func _apply_constraints() -> void:
	body_node_local_pos = get_body_node_local_pos()
	self_position = position + half_size_vec
	
	var to_marker: Vector2 = self_position - body_node_local_pos
	var distance: float = to_marker.length()
	
	if distance < MIN_radius:
		to_marker = to_marker.normalized() * MIN_radius
		distance = MIN_radius
	elif distance > MAX_radius:
		to_marker = to_marker.normalized() * MAX_radius
		distance = MAX_radius
	
	var angle_in_rigid: float = to_marker.angle()
	Vector_angle = angle_in_rigid - root_body_offset_angle
	Vector_magnitude = distance
	
	var new_pos: Vector2 = body_node_local_pos + to_marker
	position = new_pos - half_size_vec

func _move_target() -> void:
	if not shoulder or not forearm or not fist:
		return
	
	# Получаем позицию маркера в локальных координатах Rigid_Boxer
	var target_local: Vector2 = position + half_size_vec
	
	# Получаем позицию плеча в локальных координатах Rigid_Boxer
	var shoulder_local: Vector2 = parent_link.to_local(shoulder.global_position)
	
	# Вектор от плеча к маркеру
	var to_target: Vector2 = target_local - shoulder_local
	var dist: float = to_target.length()
	
	# Ограничиваем расстояние
	dist = clamp(dist, 0.001, max_reach)
	
	# === IK ===
	var cos_a: float = (length_a * length_a + dist * dist - length_b * length_b) / (2 * length_a * dist)
	var angle_a: float = acos(clamp(cos_a, -1.0, 1.0))
	
	var base_angle_val: float = to_target.angle()
	var shoulder_angle: float = base_angle_val + angle_a * bend_dir
	
	var cos_b: float = (length_a * length_a + length_b * length_b - dist * dist) / (2 * length_a * length_b)
	var angle_b: float = acos(clamp(cos_b, -1.0, 1.0))
	
	var elbow_angle: float = -(PI - angle_b)
	if bend_positive:
		elbow_angle = PI - angle_b
	
	# === ПРИМЕНЯЕМ ПОВОРОТЫ ===
	shoulder.rotation = shoulder_angle + Shoulder_offset - root_body_offset_angle
	forearm.rotation = elbow_angle
	
	# === КУЛАК ===
	var elbow_local: Vector2 = shoulder_local + Vector2.RIGHT.rotated(shoulder_angle) * length_a
	var hand_local: Vector2 = elbow_local + Vector2.RIGHT.rotated(shoulder_angle + elbow_angle) * length_b
	
	fist.global_position = parent_link.to_global(hand_local)
	
	Vector_angle = base_angle_val - root_body_offset_angle
	Vector_magnitude = dist

func _rotate_to_angle(param_angle: float) -> void:
	var angle_rad: float = param_angle #deg_to_rad(param_angle)
	
	body_node_local_pos = get_body_node_local_pos()
	
	var angle_in_rigid: float = angle_rad + root_body_offset_angle
	var new_pos: Vector2 = body_node_local_pos + Vector2.RIGHT.rotated(angle_in_rigid) * Vector_magnitude
	
	position = new_pos - half_size_vec
	
	_apply_constraints()
	_move_target()
	
	queue_redraw()

func sync_markers_group() -> void:
	root_body_offset_angle = body_node.rotation
	
	body_node_local_pos = get_body_node_local_pos()
	
	var angle_in_rigid: float = Vector_angle + root_body_offset_angle
	var new_pos: Vector2 = body_node_local_pos + Vector2.RIGHT.rotated(angle_in_rigid) * Vector_magnitude
	
	position = new_pos - half_size_vec
	
	_move_target()
	queue_redraw()

func _push_STUN_hand() -> void:
	if stun_Koeff == MAX:
		if stun_force == false:
			if _Koeff_speed != _Koeff_speed_MIN:
				_Koeff_speed = _Koeff_speed_MIN
			return
	
	_Koeff_speed = clampf(_Koeff_speed + 0.004, _Koeff_speed_MIN, _Koeff_speed_MAX)
	
	if stun_force: # user forces arm use - rotation~ push force
		stun_Koeff -= _Koeff_speed
	else: # auto force arm use - rotation~ no force from user
		stun_Koeff += _Koeff_speed
	
	stun_Koeff = clampf(stun_Koeff, MIN, MAX)
	STUN_forearm.rotation = lerpf(stun_forearm_MIN_angle, stun_forearm_base_angle, stun_Koeff * stun_Koeff)
