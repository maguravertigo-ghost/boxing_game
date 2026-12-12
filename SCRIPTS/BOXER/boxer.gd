extends Node2D

@export var AnimPlayer_Hands: AnimationPlayer
@export var AnimPlayer_Head: AnimationPlayer
@export var AnimPlayer_Legs: AnimationPlayer

@export var L_ARM: Two_Bones_class
@export var R_ARM: Two_Bones_class

@export var L_ARM_collision_layer: int
@export var L_ARM_collision_mask: int
@export var R_ARM_collision_layer: int
@export var R_ARM_collision_mask: int

@export var Head_collision_layer: int
@export var Head_collision_mask: int

@export var Target_L_ARM: Marker2D
@export var Target_R_ARM: Marker2D

@export var All_Body: RigidBody2D
@export var Physical_Head: PhysicalBone2D

@export var x_dir: float = 1.0

var LEFT_FLAG:int = 0
var RIGHT_FLAG:int = 0
var BLOCK_FLAG:int = 0
var CROSS_FLAG:int = 0
var JAB_FLAG:int = 0
var UPPERCUT_FLAG:int = 0

var FLAGS_SUMM:int = 0

# head animation~
var Head_Anim_delay_MAX:int = 15
var Head_Anim_delay:int = 0

enum { BASE_STANCE, SWING, SWOOSH, JAB, CROSS, L_UPPERCUT, R_UPPERCUT, HURT_HIT, STAN, KNOCKOUT }
var state:int = BASE_STANCE

var Base_Stance:StringName = &"Base_Stance"
var Swing:StringName = &"Swing"
var Swing_L_Arm:StringName = &"Swing_L_Arm"
var Swing_R_Arm:StringName = &"Swing_R_Arm"
var Swoosh:StringName = &"Swoosh"


func _ready() -> void:
	#L_ARM.bend_positive = bend_positive
	#R_ARM.bend_positive = bend_positive
	
	#AnimPlayer_Hands.play("RESET")
	L_ARM.solve_ik(L_ARM.target.global_position)
	R_ARM.solve_ik(R_ARM.target.global_position)
	
	#AnimPlayer_Hands.stop()
	#AnimPlayer_Head.stop()
	#to_Base_Stance()
	
	if x_dir < 0: # for right boxer~
		Target_L_ARM.scale.x = x_dir
		Target_R_ARM.scale.x = x_dir
		L_ARM.x_modificator = 1.0
		R_ARM.x_modificator = 1.0
		var offset_fix:float = deg_to_rad(90.0)
		L_ARM.SHOULDER_OFFSET = offset_fix
		R_ARM.SHOULDER_OFFSET = offset_fix
	
	#L_ARM.Fist.set_collision_layer_value(L_ARM_collision_layer, true)
	#L_ARM.Fist.set_collision_mask_value(L_ARM_collision_mask, true)
	#R_ARM.Fist.set_collision_layer_value(R_ARM_collision_layer, true)
	#R_ARM.Fist.set_collision_mask_value(R_ARM_collision_mask, true)
	#Physical_Head.set_collision_layer_value(Head_collision_layer, true)
	#Physical_Head.set_collision_mask_value(Head_collision_mask, true)

func to_Base_Stance() -> void:
	#AnimPlayer_Hands.play("RESET")
	#AnimPlayer_Hands.play(Base_Stance)
	#AnimPlayer_Head.play(Base_Stance)
	#AnimPlayer_Legs.play(Base_Stance)
	pass
	

func _process(_delta: float) -> void:
	# debug info - markers~
	(Target_L_ARM.get_child(1) as Label).text = "Left : " + str(Vector2i(Target_L_ARM.position))
	(Target_R_ARM.get_child(1) as Label).text = "Right : " + str(Vector2i(Target_R_ARM.position))
	
	# Flags~
	if Input.is_action_just_pressed("ui_left"):
		LEFT_FLAG = -1
	if Input.is_action_just_pressed("ui_right"):
		RIGHT_FLAG = +1
	if Input.is_action_just_released("ui_left"):
		LEFT_FLAG = 0
	if Input.is_action_just_released("ui_right"):
		RIGHT_FLAG = 0
	
	# ACTIONS: BLOCK / CROSS / JAB / UPPERCUT
	if Input.is_action_just_pressed("block"):
		BLOCK_FLAG = +1
	if Input.is_action_just_released("block"):
		BLOCK_FLAG = 0
	if Input.is_action_just_pressed("cross"):
		CROSS_FLAG = +1
	if Input.is_action_just_released("cross"):
		CROSS_FLAG = 0
	if Input.is_action_just_pressed("jab"):
		JAB_FLAG = +1
	if Input.is_action_just_released("jab"):
		JAB_FLAG = 0
	if Input.is_action_just_pressed("uppercut"):
		UPPERCUT_FLAG = +1
	if Input.is_action_just_released("uppercut"):
		UPPERCUT_FLAG = 0
	
	# check~
	FLAGS_SUMM = LEFT_FLAG + RIGHT_FLAG
	if FLAGS_SUMM != 0:
		# add impulse~
		#prints("+")
		pass
		#All_Body.apply_impulse(Vector2(FLAGS_SUMM * 20000, -20000), Vector2(100 * FLAGS_SUMM, 200))
	
	# { BASE_STANCE, SWING, SWOOSH, JAB, CROSS, L_UPPERCUT, R_UPPERCUT, HURT_HIT, STAN, KNOCKOUT }
	match state:
		BASE_STANCE:
			# Head anim~
			#Head_Anim_delay += 1
			#if Head_Anim_delay == Head_Anim_delay_MAX:
				##AnimPlayer_Head.play(Base_Stance)
				#Head_Anim_delay = randi_range(0,10)
			
			pass
			
			
			# check for action~
			if BLOCK_FLAG == 1:
				pass
			else:
				if CROSS_FLAG == 1:
					pass
				else:
					if JAB_FLAG == 1:
						pass
					else:
						if UPPERCUT_FLAG == 1:
							pass
		SWING:
			pass
		SWOOSH:
			pass
		JAB:
			pass
		CROSS:
			pass
		L_UPPERCUT:
			pass
		R_UPPERCUT:
			pass
		HURT_HIT:
			pass
		STAN:
			pass
		KNOCKOUT:
			pass
	
	
	
	
	
