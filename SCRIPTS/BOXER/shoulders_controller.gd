## Controller to manage (arms) SHOULDERS states~ left/right arm offset~
@icon("res://ASSETS/ICONS/icon_controller.png")
class_name SHOULDERS_Controller_class
extends Node

# params~
@export var Boxer_link:Rigid_Boxer_class
@export var L_ARM_Controller:ARM_Controller_class
@export var R_ARM_Controller:ARM_Controller_class

# we use: Boxer_link.Boxer_side to have right facing~

enum { MOVE, LEFT_SH, RIGHT_SH, NONE, OFF }
var motion_state:int = OFF # shoulders are on their state~

var MIN:float = 0.0
var MAX:float = 1.0

var Negtive:float = -1.0
var Positive:float = +1.0

var shoulders_offset:float = MIN
var left_arm_offset:float = shoulders_offset
var right_arm_offset:float = shoulders_offset

var _Koeff:float = MIN
var koeff_speed:float = 0.10
var speed_Dir:float = Positive

var MIN_distance:float = MIN
var MAX_distance:float = 30.0

var forward_Shoulder:int = NONE
var get_back_first:bool = false

# init~
func _ready() -> void:
	
	pass

# process~
func _process(_delta: float) -> void:
	match motion_state:
		MOVE:
			# interpolate shoulders_offset
			if get_back_first:
				_Koeff -= koeff_speed
			else:
				_Koeff += koeff_speed
			_Koeff = clampf(_Koeff, MIN, MAX)
			
			shoulders_offset = lerpf(MIN_distance, MAX_distance, _Koeff)
			
			match forward_Shoulder:
				LEFT_SH:
					left_arm_offset  = +shoulders_offset
					right_arm_offset = -shoulders_offset
				RIGHT_SH:
					left_arm_offset  = -shoulders_offset
					right_arm_offset = +shoulders_offset
			
			if get_back_first:
				if _Koeff == MIN:
					get_back_first = false
			else:
				if _Koeff == MAX:
					motion_state = OFF
			
			pass

# utils~
func Right_Shoulder_Forward() -> void:
	# we move right shoulder forward~
	motion_state = MOVE
	forward_Shoulder = RIGHT_SH
	if right_arm_offset < MIN:
		get_back_first = true
	else:
		get_back_first = false

func Left_Shoulder_Forward() -> void:
	# we move left shoulder forward~
	motion_state = MOVE
	forward_Shoulder = LEFT_SH
	if left_arm_offset > MIN:
		get_back_first = true
	else:
		get_back_first = false

func Move_Shoulders_to_base() -> void:
	pass
