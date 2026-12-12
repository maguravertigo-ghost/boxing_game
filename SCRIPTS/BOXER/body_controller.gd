## State machine for Body part of Rigid Boxer~
@icon("res://ASSETS/ICONS/icon_controller.png")
class_name BODY_Controller_class
extends Node

var MIN:float = 0.0
var MAX:float = 1.0

@export var Boxer_link:Rigid_Boxer_class

# link to marker~
@export var target_Body:Drag_Marker_EX_class

# params~
enum HS_BODY{ BASE, STUN, KNOCKOUT, HURT_BACK, GET_BACK, OFF }
var body_state:int = HS_BODY.BASE

# === ПАРАМЕТРЫ ТЕЛА ===
# for STUN~
var stun_bounce_counter:int = 0
var stun_bounce_counter_MAX:int = 7

# angles~
var body_base_angle:float = deg_to_rad(0.0)
var body_current_angle:float = deg_to_rad(0.0)

var body_MIN_angle:float = deg_to_rad(-3.5)
var body_MAX_angle:float = deg_to_rad(1.5)

# speed & koeff values~
var body_Koeff:float = 0.5
var body_Koeff_dir:float = -1.0

var body_speed:float = 0.045

# some other params~???

# debug~
var HS_BODY_keys:Array

# init~
func _ready() -> void:
	HS_BODY_keys = HS_BODY.keys()
	
	body_base_angle = deg_to_rad(0.0)
	body_current_angle = body_base_angle

func to_base() -> void:
	target_Body._reset_Marker(body_base_angle)
	body_state = HS_BODY.BASE
	body_Koeff = G.MIN

# process~ state machine~
func _process(_delta: float) -> void:
	# === ОБНОВЛЕНИЕ ГОЛОВЫ ===
	# Body logic description:
	# In main state - boxer body stays straight~
	# when oppo lands any hit in (this)boxer body - we push boxer back~
	# when in STUN~ bodu moves as pendulum~ with counter~
	# when in KO~ body falling down~
	
	if body_state == HS_BODY.OFF: return # BREAKPOINT - skip~
	
	match body_state:
		HS_BODY.BASE:
			pass
		HS_BODY.STUN:
			body_Koeff += body_speed * body_Koeff_dir
			body_Koeff = clampf(body_Koeff, MIN, MAX)
			var body_angle: float = lerpf(body_MIN_angle, body_MAX_angle, body_Koeff)
			target_Body._reset_Marker(body_angle)
			
			if body_Koeff == MIN or body_Koeff == MAX:
				body_Koeff_dir *= -1
				stun_bounce_counter -= 1
				if stun_bounce_counter == MIN:
					body_current_angle = body_angle
					body_state = HS_BODY.GET_BACK
		HS_BODY.GET_BACK:
			body_Koeff += body_speed * 2.0
			body_Koeff = clampf(body_Koeff, MIN, MAX)
			var body_angle: float = lerpf(body_current_angle, body_base_angle, body_Koeff)
			target_Body._reset_Marker(body_angle)
			
			if body_Koeff == MAX:
				body_state = HS_BODY.BASE
				
				Boxer_link.return_Hands()
				#boxer_state = S.GET_BACK

func is_in_base_state() -> bool:
	return body_state == HS_BODY.BASE

func get_str_state() -> String:
	return HS_BODY_keys[body_state]

func to_OFF() -> void:
	body_state = HS_BODY.OFF

func to_KNOCKOUT() -> void:
	body_state = HS_BODY.KNOCKOUT
