## New take of Drag Maker - now we use Node2D insted of Panel~
@icon("res://ASSETS/ICONS/icon_marker.png")
class_name Drag_Marker_EX_class
extends Node2D

# params~

# markers~group~
static var Marker_in_selection:Drag_Marker_EX_class = null

var is_arm:bool = false
var debug_draw:bool = true
## РЕЖИМ РЕДАКТОРА~ - маркер можно тащить мышью (без Mouse_event_catcher)
static var editor_drag_enabled:bool = false
var debug_info:bool = true

# state machnie~
# кривые интерполяции~ (индекс используется как _koeff_multiplyer)
# NONE   - линейно
# KOEFF  - плавный разгон, резкий выброс в конце   (x^2)
# EXP    - то же, но ещё злее                      (x^3)
# SMOOTH - плавно с двух сторон: без рывков на стыке этапов
# OUT    - резкий старт, плавное торможение (для возврата руки)
enum { CATCH, OVER, PRESSED, START_DRAG, STOP_DRAG, NONE, KOEFF, EXP, SMOOTH, OUT }
var drag_state:int = CATCH
var is_active:bool = true

var parent_link:Node2D
var mouse_pos:Vector2
var last_pos:Vector2
var drag_offset:Vector2
var dist:float
var HOT_SPOT_Radius:float = 11.0
@export var Marker_Radius:float = 120.0
## радиус кружка-маркера (детекция попадания мышью = HOT_SPOT_Radius)
@export var Marker_visual_radius:float = 14.0

# links~
var Mouse_event_catcher:Mouse_Event_Catcher_class

@export var body_node:Node2D
@export var Boxer_link:Rigid_Boxer_class

# interpolation~
var is_interpolating:bool = false
var MIN:float = 0.0
var MAX:float = 1.0
var _Koeff:float = MIN
var _koeff_destination:float = MIN
var _koeff_speed:float = MIN
var _koeff_multiplyer:int = MIN

var value_MIN:float = MIN
var value_MAX:float = MIN

# main properties~
var magnitude:float = MIN
var Vector_angle:float = MIN

# debug~
var cross_width:float = 15.0

# init~
func _ready() -> void:
	#Mouse_event_catcher.mouse_is_pressed.connect(LMB_is_pressed)
	drag_state = NONE
	parent_link = get_parent()
	
	Vector_angle = MIN # body_node.position.angle_to_point(mouse_pos)
	magnitude = Marker_Radius #body_node.position.distance_to(self.position)
	self.position = body_node.position + Vector2.RIGHT.rotated(Vector_angle) * magnitude
	_rotate_body_node()

# process~
func _process(_delta: float) -> void:
	if is_active:
		drag_Marker_process()
	
	if is_interpolating:
		_Koeff += _koeff_speed
		_Koeff = clampf(_Koeff, MIN, MAX)
		var multiplyed_koeff:float = _Koeff
		match _koeff_multiplyer:
			KOEFF:
				multiplyed_koeff = _Koeff * _Koeff
			EXP:
				multiplyed_koeff = _Koeff * _Koeff * _Koeff
		
		Vector_angle = lerp_angle(value_MIN, value_MAX, multiplyed_koeff)
		_rotate_body_node()
		self.position = get_self_position_by_vec_angle_and_magnitude()
		
		queue_redraw()
		
		if _Koeff == _koeff_destination:
			is_interpolating = false
			is_active = true

# utils~
func _reset_Marker(param_Vector_angle:float = MIN) -> void:
	Vector_angle = param_Vector_angle
	_rotate_body_node()
	self.position = get_self_position_by_vec_angle_and_magnitude()
	
	queue_redraw()

func get_self_position_by_vec_angle_and_magnitude() -> Vector2:
	return body_node.position + Vector2.RIGHT.rotated(Vector_angle) * magnitude

## Нажата ли ЛКМ~ (в редакторе ловим напрямую, без Mouse_event_catcher)
func mouse_down() -> bool:
	if Mouse_event_catcher != null:
		return Mouse_event_catcher.is_pressed
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func drag_Marker_process() -> void:
	if not editor_drag_enabled:
		return # вне редактора маркеры не таскаются~
	# state machine~ CATCH, OVER, PRESSED, START_DRAG, STOP_DRAG
	match drag_state:
		CATCH:
			if Drag_Marker_EX_class.Marker_in_selection == null:
				mouse_pos = self.get_local_mouse_position()
				dist = Vector2.ZERO.distance_to(mouse_pos)
				if dist < HOT_SPOT_Radius:
					
					pass
					
					drag_state = OVER
		
		OVER:
			mouse_pos = self.get_local_mouse_position()
			dist = Vector2.ZERO.distance_to(mouse_pos)
			if dist > HOT_SPOT_Radius:
				
				pass
				
				drag_state = CATCH
				return
			
			if mouse_down():
				Drag_Marker_EX_class.Marker_in_selection = self
				
				drag_state = PRESSED
		
		PRESSED:
			mouse_pos = self.get_local_mouse_position()
			pass
			drag_offset = -mouse_pos
			self.position = parent_link.get_local_mouse_position() + drag_offset
			last_pos = self.position
			
			drag_state = START_DRAG
		
		START_DRAG:
			# Обновляем Vector_angle и magnitude ПОСЛЕДИ (для отрисовки)
			mouse_pos = parent_link.get_local_mouse_position()
			Vector_angle = body_node.position.angle_to_point(mouse_pos)
			magnitude = Marker_Radius #body_node.position.distance_to(self.position)
			if is_arm:
				self.position = mouse_pos + drag_offset
			else:
				self.position = body_node.position + Vector2.RIGHT.rotated(Vector_angle) * magnitude
			
			# в редакторе позу НЕ решаем - маркер просто под мышью
			if is_arm and (self as Drag_Arm_IK_EX_class) != null:
				var arm: Drag_Arm_IK_EX_class = self as Drag_Arm_IK_EX_class
				if arm.editor_pose_mode:
					Vector_angle = body_node.position.angle_to_point(self.position)
					magnitude = self.position.distance_to(body_node.position)
				else:
					_solve_self()
			else:
				_solve_self()
			
			if not mouse_down():
				Drag_Marker_EX_class.Marker_in_selection = null
				
				drag_state = STOP_DRAG
		
		STOP_DRAG:
			pass
			
			drag_state = CATCH
	
	queue_redraw()

func _solve_self() -> void:
	_rotate_body_node()

func _rotate_body_node() -> void:
	body_node.rotation = Vector_angle

func _set_interpolation(param_angle:float, param_speed:float, param_multiplyer:int = EXP) -> void:
	is_active = false
	
	_koeff_speed = param_speed
	_koeff_multiplyer = param_multiplyer
	if _koeff_speed > MIN:
		_Koeff = MIN
		_koeff_destination = MAX
		value_MIN = Vector_angle
		value_MAX = param_angle
		Vector_angle = value_MIN
	else:
		_Koeff = MAX
		_koeff_destination = MIN
		value_MIN = param_angle
		value_MAX = Vector_angle
		Vector_angle = value_MAX
	
	is_interpolating = true

# draw~
func _draw_cross(center: Vector2, cross_size: float, color: Color, width: float = 1.0) -> void:
	draw_line(Vector2(center.x - cross_size, center.y), Vector2(center.x + cross_size, center.y), color, width)
	draw_line(Vector2(center.x, center.y - cross_size), Vector2(center.x, center.y + cross_size), color, width)

func _draw() -> void:
	if not G.DEBUG_DRAW:
		return # N - скрыть всю отладочную отрисовку суставов/костей/маркеров~
	
	#magnitude = body_node.position.distance_to(self.position)
	#Vector_angle = body_node.position.angle_to_point(self.position)
	
	var dest_vec:Vector2 = Vector2.RIGHT.rotated(Vector_angle) * magnitude
	if not debug_draw:
		return # маркер скрыт (N) - кости тоже не рисуем~
	
	# bone / limb root~ (небольшой крест - чтобы понимать где сустав)
	_draw_cross(-dest_vec, cross_width * 0.5, Color.RED, 1.0)
	# connector line~
	draw_line(-dest_vec, Vector2.ZERO, Color.LAWN_GREEN, 1.0)
	
	# hotspot~`
	var cont_Color:Color
	var fill_Color:Color
	
	match drag_state:
		CATCH:
			cont_Color = Color.AQUA
			fill_Color = Color.AQUA
			fill_Color.a = 0.5
		OVER:
			cont_Color = Color.ORANGE_RED
			fill_Color = Color.ORANGE
			fill_Color.a = 0.85
		PRESSED:
			cont_Color = Color.ORANGE_RED
			fill_Color = Color.RED
			fill_Color.a = 0.85
		START_DRAG:
			cont_Color = Color.ORANGE
			fill_Color = Color.RED
			fill_Color.a = 0.0
	
	# МАРКЕР - КРУГ~: синий полупрозрачный + светлая обводка (не чёрный!)
	var marker_fill:Color = Color(0.25, 0.60, 1.0, 0.45)
	var marker_line:Color = Color(0.70, 0.90, 1.0, 0.95)
	if drag_state == OVER or drag_state == PRESSED or drag_state == START_DRAG:
		marker_fill = Color(0.45, 0.75, 1.0, 0.65)
		marker_line = Color.WHITE
	draw_circle(Vector2.ZERO, Marker_visual_radius, marker_fill, true)
	draw_circle(Vector2.ZERO, Marker_visual_radius, marker_line, false, 2.0)
	# точка в центре - сам "сустав"~
	draw_circle(Vector2.ZERO, 2.0, marker_line, true)
