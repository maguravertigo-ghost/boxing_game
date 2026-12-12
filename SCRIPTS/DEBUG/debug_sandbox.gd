## For debugging purposes
class_name DebugSandbox_class
extends Control

@export var PARTICLES_SERVER:PARTICLES_SERVER_class
@export var Test_Marker:Drag_Arm_IK_EX_class

@export var Boxer_LEFT_link:Rigid_Boxer_class
@export var Boxer_RIGHT_link:Rigid_Boxer_class

var Kappa_SRC = preload("res://SCENES/GAMEPLAY/kappa.tscn")

var Kappa_STACK:Array = []

var MAX_blood:int = 0

func _ready() -> void:
	Boxer_LEFT_link.FLAGS.exibition_mode = false
	Boxer_RIGHT_link.FLAGS.exibition_mode = false
	
	Boxer_RIGHT_link.L_ARM_Controller.target_Arm.flip_elbow = true
	Boxer_RIGHT_link.R_ARM_Controller.target_Arm.flip_elbow = true

func _process(_delta: float) -> void:
	if Test_Marker:
		if not Test_Marker.is_interpolating:
			if Input.is_action_just_pressed("test"):
				# auto rotate Marker~
				var current_angle:float = Test_Marker.Vector_angle
				var current_magnitude:float
				if Test_Marker.magnitude < Test_Marker.max_len:
					current_magnitude = Test_Marker.max_len
				else:
					current_magnitude = 20.0
				var angle_range:float = randf_range(-30.0, 30.0)
				var add_angle:float = deg_to_rad(angle_range)
				# set_IK_interpolation(param_magnitude:float, param_angle:float, param_speed:float, param_multiplyer:int = NONE) -> void:
				Test_Marker.set_IK_interpolation(current_magnitude, (current_angle + add_angle), 0.15, Drag_Marker_EX_class.EXP)
			
			if Input.is_action_just_pressed("W_action"):
				var current_angle:float = Test_Marker.Vector_angle
				var angle_range:float = randf_range(-30.0, 30.0)
				var add_angle:float = deg_to_rad(angle_range)
				# set_IK_interp_rotary(param_angle:float, param_speed:float, param_multiplyer:int = NONE) -> void:
				Test_Marker.set_IK_interp_rotary((current_angle + add_angle), 0.015, Drag_Marker_EX_class.EXP)
			
			if Input.is_action_just_pressed("A_action"):
				var current_angle:float = Test_Marker.Forearm_node.rotation
				var angle_range:float = randf_range(-30.0, 30.0)
				var add_angle:float = deg_to_rad(angle_range)
				var final_angle:float = clampf((current_angle + add_angle), -150.0, 0.0)
				# set_IK_interp_rotary(param_angle:float, param_speed:float, param_multiplyer:int = NONE) -> void:
				Test_Marker.set_IK_interp_forearm(final_angle, 0.015, Drag_Marker_EX_class.EXP)
			
			if Input.is_action_just_pressed("D_action"):
				Test_Marker.set_IK_jitter(0.5, Drag_Marker_EX_class.NONE)

#func Clear_ALL_Kappas() -> void:
	#for Kappa_link:Kappa_class in Kappa_STACK:
		#Kappa_link.queue_free()
	#
	#Kappa_STACK.clear()
