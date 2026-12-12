## Controller to manage arm states~ left/right arm~
@icon("res://ASSETS/ICONS/icon_controller.png")
class_name ARM_Controller_class
extends Node

@export var Boxer_link:Rigid_Boxer_class

# link to marker~
@export var target_Arm:Drag_Arm_IK_EX_class

# params~
enum HS{ BASE, SWING, RELEASE, JITTER, GET_BACK, BLOCK, UPPERCUT, RADIAL, STUN, OFF }
var arm_state:int = HS.BASE

# angles~
@export var vec_base:Vector2 = Vector2(128.781, -280.857)
@export var vec_block:Vector2 = Vector2(81.08588, -302.3246)
@export var vec_swing_cross:Vector2 = Vector2(96.78101, -244.857)
@export var vec_release_cross:Vector2 = Vector2(208.0859, -300.3246)
@export var vec_windup_uppercut:Vector2 = Vector2(75.08588, -145.3246)
@export var vec_release_uppercut:Vector2 = Vector2(99.87361, -367.6294)
@export var vec_stun:Vector2 = Vector2(92.33163, -135.1758)

# speed & koeff values~

# some other params~???

# debug~
var HS_ARM_keys:Array

# init~
func _ready() -> void:
	HS_ARM_keys = HS.keys()

func to_base() -> void:
	target_Arm._reset_Marker(vec_base.x, vec_base.y)
	arm_state = HS.BASE

func to_BASE(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.GET_BACK
	target_Arm.set_IK_interpolation(vec_base.x, vec_base.y, param_speed * param_Stamina, Drag_Marker_EX_class.KOEFF)

func to_SWING(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.SWING
	target_Arm.set_IK_interpolation(vec_swing_cross.x, vec_swing_cross.y, param_speed * param_Stamina, Drag_Marker_EX_class.KOEFF)

func to_RELEASE(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.RELEASE
	target_Arm.set_IK_interpolation(vec_release_cross.x, vec_release_cross.y, param_speed * param_Stamina, Drag_Marker_EX_class.KOEFF)

func to_JITTER(param_speed:float) -> void:
	arm_state = HS.JITTER
	target_Arm.set_IK_jitter(param_speed, Drag_Marker_EX_class.KOEFF)

func to_BLOCK(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.BLOCK
	target_Arm.set_IK_interpolation(vec_block.x, vec_block.y, param_speed * param_Stamina, Drag_Marker_EX_class.KOEFF)


# process~ state machine~
func _process(_delta: float) -> void:
	# === HAND ( - ARM - ) UPDATE state-machine ===
	# ARM logic description:
	# In main state - boxer stand still - in main (base) stance~
	# arms - do some kind of twitch motions - short moves to imitate punches~
	# any punch (CROSS/JAB) has FOUR phases: 
	# I  : SWING - accumulate power in arm - cut hand in elbow~ / opposite hand goes to block~ / move shoulders offset~
	# II : RELEASE - throw hand to opponent's head direction [ activate Sensor_Area here / apply physics impulse ]~
	# III: JITTER - short vibration of fist - in case of punch is missed~
	# IV: GET_BACK - return hand to base postition~
	# any punch (UPPERCUT) has FOUR phases: 
	# I  : UPPERCUT - accumulate power in arm (angle near 90 degrees) - cut hand in elbow~ / opposite hand goes to block~ / move shoulders offset~
	# II : RADIAL - throw hand to opponent's head direction [ activate Sensor_Area here / apply physics impulse ]~
	# III: JITTER - short vibration of fist - in case of punch is missed~
	# IV: GET_BACK - return hand to base postition~
	
	if arm_state == HS.OFF: return # BREAKPOINT - skip~
	
	match arm_state:
		HS.BASE:
			#prints("arm_state == ", HS_ARM_keys[arm_state])
			pass
		
		HS.SWING:  # Замах для кросса
			if target_Arm.is_interpolating == false:
				# animation: HS.SWING is done~ 
				#param_start_pos = target_Arm.position
				## LA_release_cross + rnd offset angle
				#param_final_pos = calculate_final_arm_angle(LA_release_cross, target_Arm.body_node_local_pos)
				#target_Arm.set_interpolation(param_start_pos, param_final_pos, cross_release_anim_speed * Stamina, MAX, Drag_Marker_class.KOEFF)
				
				#PHYSICS.apply_impulse_custom(Vector2(300 * Boxer_side, -50)) # dash forward~
				#
				#Area_Switch(Area_L_ARM, true)
				
				#change_Stamina(-Cross_cost)
				#arm_state = HS.RELEASE # next state~
				
				to_RELEASE(Boxer_link.cross_release_anim_speed, Boxer_link.Stamina)
				prints("arm_state == ", HS_ARM_keys[arm_state])
		
		HS.RELEASE:  # Выброс
			if target_Arm.is_interpolating == false:
				
				to_JITTER(0.5)
				prints("arm_state == ", HS_ARM_keys[arm_state])
		
		HS.JITTER:  # Подергивание
			if target_Arm.is_interpolating == false:
				to_BASE(Boxer_link.back_limb_anim_speed, Boxer_link.Stamina)
				
				arm_state = HS.GET_BACK
				prints("arm_state == ", HS_ARM_keys[arm_state])
		
		HS.GET_BACK:
			if target_Arm.is_interpolating == false:
				
				arm_state = HS.OFF
				prints("arm_state == ", HS_ARM_keys[arm_state])
		
		HS.BLOCK:
			if target_Arm.is_interpolating == false:
				
				arm_state = HS.OFF
		
		HS.UPPERCUT:  # Замах для апперкота
			if target_Arm.is_interpolating == false:
				#PHYSICS.apply_impulse_custom(Vector2(380 * Boxer_side, -PHYSICS.jump_uppercut))
				#
				#var start_angle:float = target_Arm.Vector_angle
				#var final_angle:float = start_angle - L_ARM_uppercut_angle # = deg_to_rad(125.0)
				#target_Arm.set_radial_interpolation(final_angle, uppercut_release_anim_speed * Stamina, MAX, Drag_Marker_class.NONE)
				#
				#Area_Switch(Area_L_ARM, true)
				#
				#change_Stamina(-Uppercut_cost)
				arm_state = HS.RADIAL
		
		HS.RADIAL:  # Выброс апперкота
			#prints("target_Arm.Vector_angle = ", (target_Arm.Vector_angle))
			if target_Arm.is_interpolating == false:
				#jitter_delay = jitter_delay_MAX
				#var body_node_pos:Vector2 = target_Arm.body_node_local_pos
				#jitter_base_angle = body_node_pos.angle_to_point(target_Arm.position)
				
				arm_state = HS.JITTER
		
		HS.OFF:
			if target_Arm.is_interpolating == false:
				Boxer_link.boxer_state = Rigid_Boxer_class.S.MAIN
				Boxer_link.cross_done = true
				
				arm_state = HS.BASE
				prints("arm_state == ", HS_ARM_keys[arm_state])

func is_in_base_state() -> bool:
	return arm_state == HS.BASE

func get_str_state() -> String:
	return HS_ARM_keys[arm_state]

func to_OFF() -> void:
	arm_state = HS.OFF

func to_KNOCKOUT() -> void:
	#arm_state = HS.KNOCKOUT
	pass
