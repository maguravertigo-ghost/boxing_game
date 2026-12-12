## Базовый Dragable маркер
class_name Drag_Marker_class
extends Panel

var MIN:float = 0.0
var MAX:float = 1.0

@export var debug_info: bool = true
@export var debug_draw: bool = true
@export var prefix_str: String = ""

@export var is_root_Marker: bool = false
@export var body_node: Node2D             # BODY
@export var parent_link: Node2D           # Rigid_Boxer

# === Ограничения ===
@export var MIN_radius: float = 120.0
@export var MAX_radius: float = 120.0
@export var base_angle: float = 0.0

@export var MIN_angle: float = -180.0
@export var MAX_angle: float = 180.0
@export var fixed_radius: float = 120.0

var is_arm:bool = false

var root_body_offset_angle: float = 0.0

enum { WAIT, DRAG, NONE, KOEFF, EXP, LINEAR, RADIAL }
var state: int = WAIT

var is_pressed: bool = false
var is_dragging: bool = false

var mouse_pos: Vector2
var old_pos: Vector2
var center_pos: Vector2
var drag_offset: Vector2 = Vector2.ZERO

var size_vec: Vector2 = Vector2(40, 40)
var half_size_vec: Vector2 = size_vec / 2.0

var label_link: Label

## Vector param - magnitude
var Vector_magnitude: float
var Vector_angle: float

# === ПРОГРАММНАЯ ИНТЕРПОЛЯЦИЯ ===
var is_interpolating: bool = false
var start_pos: Vector2 = Vector2.ZERO
var final_pos: Vector2 = Vector2.ZERO
var _Koeff: float = MIN
var target_Koeff: float = MAX
var _Koeff_multiplyer: int = NONE
var anim_speed: float = 0.1
var interpolation_type:int = LINEAR
var current_pos: Vector2

var start_angle:float
var final_angle:float
var current_angle:float

var update:bool = true


func _ready() -> void:
	if scale.x < 0:
		scale.x = abs(scale.x)
		size.x = abs(size.x)
	
	mouse_filter = MOUSE_FILTER_STOP
	# курсор выставляем только когда глобальный rect положительный~
	# внутри зеркального Boxer_RIGHT (scale.x = -1) размер отрицательный
	# и движок печатает 'Rect2 size is negative' из Control::set_default_cursor_shape
	var check_rect: Rect2 = get_global_rect()
	if check_rect.size.x > 0.0 and check_rect.size.y > 0.0:
		mouse_default_cursor_shape = CURSOR_MOVE
	
	if get_child_count() > 0:
		label_link = get_child(0)
		label_link.z_index = z_index - 100
		label_link.z_as_relative = false
		label_link.modulate.a = 0.92
	
	custom_minimum_size = size_vec
	
	MIN_angle = deg_to_rad(MIN_angle)
	MAX_angle = deg_to_rad(MAX_angle)
	
	if prefix_str != "LA" and prefix_str != "RA":
		_rotate_to_angle(base_angle)
	
	if not is_root_Marker:
		pass
	
	queue_redraw()

func get_body_node_local_pos() -> Vector2:
	if not body_node or not parent_link:
		return Vector2.ZERO
	var global_pos: Vector2 = body_node.global_position
	return parent_link.to_local(global_pos)

# === ПРОГРАММНОЕ ПЕРЕМЕЩЕНИЕ ===
func move_to_position(new_pos: Vector2, speed: float = 0.1) -> void:
	# Если speed = 0 — мгновенное перемещение
	if speed == 0.0:
		position = new_pos - half_size_vec
		_apply_constraints()
		_move_target()
		queue_redraw()
		return
	
	# Иначе — плавная интерполяция
	start_pos = position + half_size_vec
	final_pos = new_pos
	_Koeff = 0.0
	anim_speed = speed
	is_interpolating = true

# === GUI ===
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_pressed = true
				mouse_pos = parent_link.get_local_mouse_position()
				old_pos = mouse_pos
			else:
				is_pressed = false

# radial interpolation - from angle to angle~
func set_radial_interpolation(param_final_angle:float, param_speed:float, param_target_Koeff:float, param_multiplyer:int = NONE) -> void:
	is_interpolating = true # ~ 
	start_angle = Vector_angle # from
	final_angle = param_final_angle # to
	
	anim_speed = param_speed # step
	target_Koeff = param_target_Koeff # end condition
	# start value
	if target_Koeff == MAX:
		_Koeff = MIN
	else:
		_Koeff = MAX
	# _multiplyer
	_Koeff_multiplyer = param_multiplyer
	interpolation_type = RADIAL

# linear interpolation - from pos to pos~
func set_interpolation(param_start_pos:Vector2, param_final_pos:Vector2, param_speed:float, param_target_Koeff:float, param_multiplyer:int = NONE) -> void:
	is_interpolating = true # ~ 
	start_pos = param_start_pos #- half_size_vec # from
	final_pos = param_final_pos #- half_size_vec # to
	anim_speed = param_speed # step
	target_Koeff = param_target_Koeff # end condition
	# start value
	if target_Koeff == MAX:
		_Koeff = MIN
	else:
		_Koeff = MAX
	# _multiplyer
	_Koeff_multiplyer = param_multiplyer
	interpolation_type = LINEAR

# В _process() обновляем интерполяцию
func _process(_delta: float) -> void:
	# === ПРОГРАММНАЯ ИНТЕРПОЛЯЦИЯ ===
	if G.SLOW_MOTION.process_skip:
		return
	
	if is_interpolating:
		update = true
		
		_Koeff += anim_speed
		_Koeff = clampf(_Koeff, MIN, MAX)
		
		if interpolation_type == LINEAR:
			if _Koeff_multiplyer == KOEFF:
				current_pos = lerp(start_pos, final_pos, _Koeff * _Koeff)
			else:
				if _Koeff_multiplyer == EXP:
					var smooth_k: float = _Koeff * _Koeff * _Koeff #smoothstep(MIN, MAX, _Koeff)
					current_pos = lerp(start_pos, final_pos, smooth_k)
				else:
					current_pos = lerp(start_pos, final_pos, _Koeff)
			position = current_pos# - half_size_vec # ???
		else:
			# RADIAL
			if _Koeff_multiplyer == KOEFF:
				current_angle = lerp(start_angle, final_angle, _Koeff * _Koeff)
			else:
				if _Koeff_multiplyer == EXP:
					var smooth_k: float = _Koeff * _Koeff * _Koeff #smoothstep(MIN, MAX, _Koeff)
					current_angle = lerp(start_angle, final_angle, smooth_k)
				else:
					current_angle = lerp(start_angle, final_angle, _Koeff)
			#
			#prints("start_angle = ",rad_to_deg(start_angle)," / final_angle = ",rad_to_deg(final_angle)," / current_angle = ",rad_to_deg(current_angle))
			#var node_pos:Vector2 = get_body_node_local_pos()
			#position.x = cos(current_angle) * Vector_magnitude + node_pos.x
			#position.y = sin(current_angle) * Vector_magnitude + node_pos.y
			#var diff: float = start_angle - final_angle
			#if abs(diff) > PI:
				#if diff > 0:
					#current_angle -= TAU
				#else:
					#current_angle += TAU
			#prints("diff: current_angle = ",rad_to_deg(current_angle))
			_rotate_to_angle(current_angle)
			update = false
		
		# === ВАЖНО: обновляем ограничения и цель ===
		if update:
			_apply_constraints()
			_move_target()
			queue_redraw()
		
		if _Koeff == target_Koeff:
			is_interpolating = false
	
	# === РУЧНОЕ ПЕРЕТАСКИВАНИЕ ===
	# debug - reset angle 
	if is_root_Marker:
		if Input.is_action_just_released("test"):
			_rotate_to_angle(0.0)
			sync_markers_group()
			return
	
	match state:
		WAIT:
			if is_arm:
				_push_STUN_hand()
			
			if is_pressed:
				mouse_pos = parent_link.get_local_mouse_position()
				if old_pos != mouse_pos:
					drag_offset = position - mouse_pos
					is_dragging = true
					state = DRAG
		DRAG:
			if is_pressed:
				mouse_pos = parent_link.get_local_mouse_position()
				if old_pos != mouse_pos:
					position = mouse_pos + drag_offset
					old_pos = mouse_pos
					
					_apply_constraints()
					_move_target()
					
					if is_root_Marker:
						sync_markers_group()
					
					queue_redraw()
			else:
				is_dragging = false
				state = WAIT
	
	if debug_info: # and label_link:
		label_link.text = prefix_str
		label_link.text += "\nis_dragging: " + str(is_dragging)
		label_link.text += "\nself pos: " + str(position + half_size_vec)
		label_link.text += "\nbody_node rot: " + str(rad_to_deg(body_node.rotation))
		label_link.text += "\nv ang: " + str(rad_to_deg(Vector_angle))
		label_link.text += "\nanim: " + str(is_interpolating)

# root method~
func sync_markers_group() -> void:
	var self_modifyed: Drag_Body_class = self as Drag_Body_class
	if self_modifyed and self_modifyed.linked_drags:
		var root_angle: float = body_node.rotation
		for Drag_: Drag_Marker_class in self_modifyed.linked_drags:
			var body_node_local_pos_val: Vector2 = Drag_.get_body_node_local_pos() - half_size_vec
			Drag_.root_body_offset_angle = root_angle
			Drag_.position = body_node_local_pos_val + Vector2.RIGHT.rotated(Drag_.Vector_angle + Drag_.root_body_offset_angle) * Drag_.Vector_magnitude
			Drag_.queue_redraw()

# === VIRTUAL METHODS ===
func _move_target() -> void:
	push_error("Метод _move_target() должен быть переопределен в дочернем классе! : ", prefix_str)

func _rotate_to_angle(_param_angle: float) -> void:
	push_error("Метод _rotate_to_angle() должен быть переопределен в дочернем классе!", prefix_str)

func _apply_constraints() -> void:
	push_error("Метод _apply_constraints() должен быть переопределен в дочернем классе!", prefix_str)

func _draw() -> void:
	_draw_cross(half_size_vec, 12.0, Color.RED, 1.5)
	
	if not debug_draw:
		return
	if not G.Debug_flag:
		return
	
	var vitual_body_pos: Vector2 = half_size_vec - Vector2.RIGHT.rotated(Vector_angle + root_body_offset_angle) * Vector_magnitude
	
	_draw_cross(vitual_body_pos, 12.0, Color.SADDLE_BROWN, 1.5)
	draw_line(half_size_vec, vitual_body_pos, Color.AQUA, 2)
	
	# round bounds - bound radius~
	#draw_circle(vitual_body_pos, MIN_radius, Color.BLUE, false, 1.5)
	#draw_circle(vitual_body_pos, MAX_radius, Color.BLUE, false, 1.5)
	
	if not is_root_Marker:
		# draw lines - bounds - sector~ min/max angle~
		#var segment_line_pos: Vector2
		#segment_line_pos = vitual_body_pos + Vector2.RIGHT.rotated(MIN_angle + root_body_offset_angle) * Vector_magnitude
		#draw_line(vitual_body_pos, segment_line_pos, Color.RED, 1.5)
		#segment_line_pos = vitual_body_pos + Vector2.RIGHT.rotated(MAX_angle + root_body_offset_angle) * Vector_magnitude
		#draw_line(vitual_body_pos, segment_line_pos, Color.RED, 1.5)
		
		# === ДЛЯ РУК ===
		if prefix_str == "LA" or prefix_str == "RA":
			var self_modifyed: Drag_Arm_class = self as Drag_Arm_class
			if self_modifyed and self_modifyed.shoulder and self_modifyed.forearm and self_modifyed.fist:
				var shoulder_global: Vector2 = self_modifyed.shoulder.global_position
				var forearm_global: Vector2 = self_modifyed.forearm.global_position
				var fist_global: Vector2 = self_modifyed.fist.global_position
				
				var panel_global: Vector2 = global_position
				var shoulder_local: Vector2 = shoulder_global - panel_global
				var forearm_local: Vector2 = forearm_global - panel_global
				var fist_local: Vector2 = fist_global - panel_global
				
				draw_line(shoulder_local, forearm_local, Color.YELLOW, 2.5)
				draw_line(forearm_local, fist_local, Color.ORANGE, 2.5)
				
				draw_circle(shoulder_local, 4.0, Color.YELLOW)
				draw_circle(forearm_local, 4.0, Color.ORANGE)
				draw_circle(fist_local, 4.0, Color.RED)

func _draw_cross(center: Vector2, cross_size: float, color: Color, width: float = 1.0) -> void:
	draw_line(Vector2(center.x - cross_size, center.y), Vector2(center.x + cross_size, center.y), color, width)
	draw_line(Vector2(center.x, center.y - cross_size), Vector2(center.x, center.y + cross_size), color, width)
	draw_circle(center, 2.0, color)

func _push_STUN_hand() -> void:
	pass
