## State machine for Head part of Rigid Boxer~
@icon("res://ASSETS/ICONS/icon_controller.png")
class_name HEAD_Controller_class
extends Node

@export var Boxer_link:Rigid_Boxer_class

# link to marker~
@export var target_Head:Drag_Marker_EX_class

# params~
enum S{ BASE, HURT_BACK, GET_BACK, KNOCKOUT, OFF }
var head_state:int = S.BASE

# angles~
var head_base_angle: float = deg_to_rad(0.0)
var head_current_angle: float = 0.0
var head_target_angle: float = 0.0
var head_MIN_angle: float = deg_to_rad(8.75)
var head_MAX_angle: float = deg_to_rad(10.25)

var head_stun_MIN_angle: float = deg_to_rad(-23.0)
var head_stun_MAX_angle: float = deg_to_rad(23.0)

var head_hurt_angle: float = deg_to_rad(-79.0)

# speed & koeff values~
var head_Koeff: float = 0.0
var head_Koeff_dir: float = 1.0

var head_speed: float = 0.09
var head_stun_sway_speed: float = 0.027
var head_stun_speed: float = 0.11

# some other params~???

# debug~
var HS_HEAD_keys:Array

# init~
func _ready() -> void:
	HS_HEAD_keys = S.keys()
	
	head_base_angle = deg_to_rad(9.0)
	head_current_angle = head_base_angle

func to_base() -> void:
	target_Head._reset_Marker(head_base_angle)
	head_state = S.BASE
	head_Koeff = G.MIN

# process~ state machine~
func _process(_delta: float) -> void:
	# === ОБНОВЛЕНИЕ ГОЛОВЫ ===
	# Head logic description:
	# In main state - boxer can move - perform attack/defence actions - punches (cross/jab/upper) / block~
	# when oppo lands any hit in (this)boxer head - we move head upward - imitaiting head bounce~ S.HURT_BACK
	# from S.HURT_BACK: when head reaches the end of motion - we turn head to base position:
	
	if head_state == S.OFF: return # BREAKPOINT - skip~
	
	match head_state:
		S.BASE:
			# swaying head~ pendulum~
			var angle_deg: float
			if Boxer_link.boxer_state == Rigid_Boxer_class.S.STUN: # more powerfull movement of head~
				head_Koeff += head_stun_sway_speed * head_Koeff_dir
				head_Koeff = clampf(head_Koeff, G.MIN, G.MAX)
				angle_deg = lerpf(head_stun_MIN_angle, head_stun_MAX_angle, head_Koeff)
			else:
				head_Koeff += head_speed * head_Koeff_dir # usual swaying~ a little bit~
				head_Koeff = clampf(head_Koeff, G.MIN, G.MAX)
				angle_deg = lerpf(head_MIN_angle, head_MAX_angle, head_Koeff)
			
			if head_Koeff_dir > 0:
				if head_Koeff == G.MAX:
					head_Koeff_dir *= -1.0 # mirror direction~
			else:
				if head_Koeff == G.MIN:
					head_Koeff_dir *= -1.0 # mirror direction~
			target_Head._reset_Marker(angle_deg)
		
		S.HURT_BACK:
			# imitate head bounce upward~
			if target_Head.is_interpolating:
				pass
			else:
				if Boxer_link.boxer_state == Rigid_Boxer_class.S.STUN:
					target_Head._set_interpolation(head_stun_MIN_angle, head_stun_sway_speed, Drag_Marker_class.NONE)
					head_Koeff = G.MIN
					head_Koeff_dir = 1.0
				else:
					target_Head._set_interpolation(head_MIN_angle, head_speed, Drag_Marker_class.NONE)
				
				head_state = S.GET_BACK
		
		S.GET_BACK:
			# return head to base angle~ turn ON - Area of Head~
			if target_Head.is_interpolating:
				pass
			else:
				head_state = S.BASE
				Boxer_link.Area_Switch(Boxer_link.Area_HEAD, true)
		
		S.KNOCKOUT:
			# imitate head bounce upward~
			if target_Head.is_interpolating:
				pass
			else:
				head_state = S.OFF

func Bounce_upwards() -> void: # move head up and back - when oppo hits~
	target_Head._set_interpolation(head_hurt_angle, head_speed, Drag_Marker_class.KOEFF)
	head_state = S.HURT_BACK

func is_in_base_state() -> bool:
	return head_state == S.BASE

func get_str_state() -> String:
	return HS_HEAD_keys[head_state]

func to_OFF() -> void:
	head_state = S.OFF

func to_KNOCKOUT() -> void:
	head_state = S.KNOCKOUT

#func HURT_Head() -> void:
	#head_current_angle = target_Head.Vector_angle
	#head_target_angle = head_hurt_angle
	#head_Koeff = G.MAX
	#head_Koeff_dir = -1.0
