## New take of boxer
class_name Rigid_Boxer_class
extends Node2D

var MIN:float = 0.0
var MAX:float = 1.0

static var min_distance_to_corner:float = 40.0
@export var Mouse_event_catcher:Mouse_Event_Catcher_class

# markers~ EX - new take~
@export var Boxer_Marker:Drag_Marker_EX_class
@export var Body_Marker:Drag_Marker_EX_class
@export var Head_Marker:Drag_Marker_EX_class
@export var R_Leg_Marker:Drag_Marker_EX_class
@export var L_Leg_Marker:Drag_Marker_EX_class
@export var R_Arm_Marker:Drag_Arm_IK_EX_class
@export var L_Arm_Marker:Drag_Arm_IK_EX_class

var base_stance_L_Leg_angle:float = 0.01111133210361
var base_stance_R_Leg_angle:float = -0.20632322132587
var base_stance_L_Arm_vec:Vector2 = Vector2(0.00806434173137, 124.004035949707)
var base_stance_R_Arm_vec:Vector2 = Vector2(0.10340346395969, 106.569229125977)

@export var Boxer_name:String = "Hesus Martines"
@export var HP_BAR:HP_Bar_class

# CONTROLLERS~
@export var HEAD_Controller:HEAD_Controller_class # head
@export var BODY_Controller:BODY_Controller_class # body
 # arms/hands~
@export var R_ARM_Controller:ARM_Controller_class # Right hand/arm~
@export var L_ARM_Controller:ARM_Controller_class # Left hand/arm~
 # legs~
@export var LEGS_Controller:HEAD_Controller_class

@export var Alpha_GROUP_ARR:Array[Sprite2D]

# STATS~
var HP_multiplyer:float = 1.0
var STR_multiplyer:float = 1.0
var CHN_multiplyer:float = 1.0
var REC_multiplyer:float = 1.0

# Stamina~ and Balance~
var Stamina:float = MAX
var Balance:float = MAX
var recovery_Stamina:float = 0.001
var MIN_Stamina:float = 0.5
var recovery_Balance:float = 0.001
var MIN_Balance:float = 0.15
# Hit cost on self Stamina~
var Cross_cost = 0.05
var Jab_cost = 0.075
var Uppercut_cost = 0.12
# Hit cost on self Block HP~
var Block_cost = 0.020

# head~
@export var head_sprite:Sprite2D
# body - tatoos~
@export var Body_tatoo:Sprite2D
# arms - tatoos~
@export var R_shoulder_tatoo:Sprite2D
@export var R_forearm_tatoo:Sprite2D
@export var L_shoulder_tatoo:Sprite2D
@export var L_forearm_tatoo:Sprite2D
# legs - tatoos~
@export var R_Leg_tatoo:Sprite2D
@export var L_Leg_tatoo:Sprite2D
# gloves~
@export var R_glove_sprite:Sprite2D
@export var L_glove_sprite:Sprite2D
# shoes~
@export var R_shoe_sprite:Sprite2D
@export var L_shoe_sprite:Sprite2D
# pants~
@export var pants_sprite:Sprite2D

# === МАРКЕРЫ (Drag_ классы) ===
@export var target_L_ARM:Drag_Arm_class
@export var target_R_ARM:Drag_Arm_class
@export var target_Head:Drag_Limb_class
@export var target_Body:Drag_Body_class
@export var target_L_LEG:Drag_Limb_class
@export var target_R_LEG:Drag_Limb_class

var Markers_ARR:Array = []
var Limbs_ARR:Array = []

# Sensors~
@export var Area_BLOCK:Area_Sensor_class
@export var Area_HEAD:Area_Sensor_class
@export var Area_BODY:Area_Sensor_class
@export var Area_L_ARM:Area_Sensor_class
@export var Area_R_ARM:Area_Sensor_class

@export var Sensor_BLOCK:Area_Sensor_EX_class
@export var Sensor_HEAD:Area_Sensor_EX_class
@export var Sensor_BODY:Area_Sensor_EX_class
@export var Sensor_L_ARM:Area_Sensor_EX_class
@export var Sensor_R_ARM:Area_Sensor_EX_class

# densor options~
var body_sensor_recharge_delay_MAX:int = 15
var body_sensor_recharge_delay:int = 0
var block_sensor_recharge_delay_MAX:int = 12
var block_sensor_recharge_delay:int = 0

var param_start_pos:Vector2
var param_final_pos:Vector2

var head_to_body_dist:float

@export var Skin_Colorizer:Skin_Colorizer_class
#@export var Gloves_Colorizer:Gloves_Colorizer_class
#@export var Pants_Colorizer:Pants_Colorizer_class
#@export var Shoes_Colorizer:Shoes_Colorizer_class

enum S{ MAIN, JAB, CROSS, UPPERCUT, BLOCK, BLOCK_OUT, HURT_HIT, SHOCK, STUN, KNOCKOUT, GET_BACK, TO_CORNER, OFF }
var boxer_state:int = S.MAIN
enum { NONE, LEFT_HAND, RIGHT_HAND }
var swing_hand_type:int = NONE
enum HS{ BASE, SWING, RELEASE, JITTER, GET_BACK, BLOCK, UPPERCUT, RADIAL, STUN, OFF }
var L_hand_state:int = HS.BASE
var R_hand_state:int = HS.BASE
var in_punch_state_now:int = NONE

# === KNOCKOUT ===
enum HS_KNOCKOUT{ PHASE_I, PHASE_II, PHASE_III, OFF }
var knockout_state:int = HS_KNOCKOUT.OFF
var HS_KNOCKOUT_keys:Array
var body_offset_Koeff:float = G.MIN
var body_offset_MIN:float = G.MIN
var body_offset_MAX:float = -35.0

enum HS_BODY{ BASE, STUN, KNOCKOUT, HURT_BACK, GET_BACK, OFF }
var body_state:int = HS_BODY.BASE

var uppercut_Hand_index:int = LEFT_HAND

var Side_LEFT:float = 1.0
var Side_RIGHT:float = -1.0
@export_enum("Left", "Right") var Boxer_side:int = 0:
	set(value):
		Boxer_side = value
	get:
		if Boxer_side == 0:
			return Side_LEFT
		else:
			return Side_RIGHT

@export var Cross_ARR:Array[Node2D] = []

# Параметры головы
#var head_base_angle:float = deg_to_rad(0.0)
#var head_current_angle:float = 0.0
#var head_target_angle:float = 0.0
#var head_Koeff:float = 0.0
#var head_Koeff_dir:float = 1.0
#var stun_bounce_counter:int = 0
#var stun_bounce_counter_MAX:int = 7
#
#var head_speed:float = 0.07
#var head_stun_sway_speed:float = 0.027
#var head_stun_speed:float = 0.11
#var head_MIN_angle:float = deg_to_rad(9.0)
#var head_MAX_angle:float = deg_to_rad(10.0)
#var head_stun_MIN_angle:float = deg_to_rad(-23.0)
#var head_stun_MAX_angle:float = deg_to_rad(23.0)
#var head_hurt_angle:float = deg_to_rad(-79.0)

# for STUN~
var stun_bounce_counter:int = 0
var stun_bounce_counter_MAX:int = 7

# === ПАРАМЕТРЫ ТЕЛА ===
var body_base_angle:float = deg_to_rad(0.0)
var body_current_angle:float = deg_to_rad(0.0)
var body_MIN_angle:float = deg_to_rad(-3.5)
var body_MAX_angle:float = deg_to_rad(1.5)
var body_Koeff:float = 0.5
var body_Koeff_dir:float = -1.0
var body_speed:float = 0.045

# legs
var L_LEG_base_angle:float = deg_to_rad(0.0)
var R_LEG_base_angle:float = deg_to_rad(11.0)

var S_keys:Array = []
var HS_keys:Array = []
var HS_HEAD_keys:Array = []
var HS_BODY_keys:Array = []

# === ПАРАМЕТРЫ ДЛЯ АНИМАЦИЙ РУК ===
var jitter_pos:Vector2
var jitter_R:float = 5.0
var jitter_delay:int = 0
var jitter_delay_CUT:int = 10
var jitter_delay_MAX:int = 17
var jitter_base_angle:float
var jitter_MIN_angle:float = deg_to_rad(-1.5)
var jitter_MAX_angle:float = deg_to_rad(+1.5)

var L_ARM_uppercut_angle:float = deg_to_rad(125.0)
var R_ARM_uppercut_angle:float = deg_to_rad(95.0)

# cross & jab :accuracy
var accuracy_MIN_angle:float = deg_to_rad(-5.5)
var accuracy_MAX_angle:float = deg_to_rad(+5.5)

var Block_delay:int = 0
var Block_delay_MAX:int = 10

var BLOCK_is_enabled:bool = false
var move_to_the_corner:bool = false

@export var Debug_Label:Label
@export var PHYSICS:Physics_Solver_class

@export var FLAGS:FLAGS_Solver_class

@export var Shadow:Sprite2D
var Shadow_base_scale:Vector2 = Vector2(3.0, 2.333)
var Shadow_base_scale_factor:float 
var shadow_texture_width:float 
# Базовый видимый размер (для масштаба 3.0)
var base_visible_width: float
@export var Marker_Head_top:Marker2D
@export var Marker_Body_bottom:Marker2D

# speeds roster~ SPEED [
var to_block_anim_speed:float = 0.12
var back_limb_anim_speed:float = 0.12
var jab_swing_anim_speed:float = 0.036
var cross_swing_anim_speed:float = 0.096
var cross_release_anim_speed:float = 0.166
var jab_release_anim_speed:float = 0.109
var uppercut_swing_anim_speed:float = 0.092
var uppercut_release_anim_speed:float = 0.166
var stun_hands_anim_speed:float = 0.166

# base values~
var base_to_block_anim_speed:float = 0.0
var base_back_limb_anim_speed:float = 0.0
var base_jab_swing_anim_speed:float = 0.0
var base_cross_swing_anim_speed:float = 0.0
var base_cross_release_anim_speed:float = 0.0
var base_jab_release_anim_speed:float = 0.0
var base_uppercut_swing_anim_speed:float = 0.0
var base_uppercut_release_anim_speed:float = 0.0
var base_stun_hands_anim_speed:float = 0.0

# === ПОЗИЦИИ РУК (Vector2(magnitude, angle_in_degrees)) ===
# Левая рука (LA)
var LA_base:Vector2 = Vector2(128.781, -280.857)
var LA_block:Vector2 = Vector2(81.08588, -302.3246)
var LA_swing_cross:Vector2 = Vector2(96.78101, -244.857)
var LA_release_cross:Vector2 = Vector2(208.0859, -300.3246)
var LA_windup_uppercut:Vector2 = Vector2(75.08588, -145.3246)
var LA_release_uppercut:Vector2 = Vector2(99.87361, -367.6294)
var LA_stun:Vector2 = Vector2(92.33163, -135.1758)

# Правая рука (RA)
var RA_base:Vector2 = Vector2(67.781, -267.857)
var RA_block:Vector2 = Vector2(49.5825, -288.6549)
var RA_swing_jab:Vector2 = Vector2(45.781, -238.857)
var RA_release_jab:Vector2 = Vector2(212.781, -284.857)
var RA_windup_uppercut:Vector2 = Vector2(60.33418, -148.4052)
var RA_release_uppercut:Vector2 = Vector2(73.33418, -364.4052)
var RA_stun:Vector2 = Vector2(29.19796, -112.9955)

# KO~
var check_summ:int # test summ~

# KO - KNOCKDOWN angles Phase I~
var KO_body_angle_ph1:float = -0.122401 # rad~
var KO_head_angle_ph1:float = -0.518735 # rad~
var KO_R_Leg_angle_ph1:float = -0.067918 # rad~
var KO_L_Leg_angle_ph1:float = -0.391965 # rad~
# arms~
var KO_R_Arm_pos_ph1:Vector2 = Vector2(152.1101, -326.9485)
var KO_L_Arm_pos_ph1:Vector2 = Vector2(122.195, -397.0973)

# KO - KNOCKDOWN angles Phase II~
var KO_body_angle_ph2:float = -1.635225 # rad~
var KO_head_angle_ph2:float = -0.589741 # rad~
var KO_R_Leg_angle_ph2:float = 0.531621 # rad~
var KO_L_Leg_angle_ph2:float = -0.182309 # rad~
# arms~
var KO_R_Arm_pos_ph2:Vector2 = Vector2(-69.57755, 14.85914)
var KO_L_Arm_pos_ph2:Vector2 = Vector2(-165.895, -79.67709)

# KO - KNOCKDOWN angles Phase III~
var KO_body_angle_ph3:float = -1.387375 # rad~
var KO_head_angle_ph3:float = 0.750160 # rad~
var KO_R_Leg_angle_ph3:float = -0.244936 # rad~
var KO_L_Leg_angle_ph3:float = 0.620424 # rad~
# arms~
var KO_R_Arm_pos_ph3:Vector2 = Vector2(-95.28831, -23.3704)
var KO_L_Arm_pos_ph3:Vector2 = Vector2(-175.6131, -133.2739)

# koeff~
var KO_Koeff_:float = MIN
var KO_speed_ph1:float = 0.25
var KO_speed_ph2:float = 0.009
var KO_speed_ph3:float = 0.15

# === ФЛАГИ ДЛЯ ОТСЛЕЖИВАНИЯ СОСТОЯНИЙ ===
var cross_done:bool = false
var jab_done:bool = false
var uppercut_done:bool = false

@export var Z_PARTS_ARR:Array[Node2D]
@export var z_index_base:int = 1000

var boxer_data:Boxer_DATA_class

func Init_Boxer() -> void:
	HP_BAR.reset(Boxer_name)
	
	if boxer_data == null:
		boxer_data = G.BOXERS_DATA[0]
	
	# recall~
	prints("RECALL: ~")
	prints("boxer_data.health: ", boxer_data.health)
	prints("boxer_data.strength: ", boxer_data.strength)
	prints("boxer_data.chin: ", boxer_data.chin)
	prints("boxer_data.recovery: ", boxer_data.recovery)
	
	HP_multiplyer = float(boxer_data.health) / 100.0
	STR_multiplyer = float(boxer_data.strength) / 100.0
	CHN_multiplyer = float(boxer_data.chin) / 100.0
	REC_multiplyer = float(boxer_data.recovery) / 100.0
	
	var float_recovery:float = float(boxer_data.recovery) / 10000.0
	recovery_Stamina = 0.001 + float_recovery
	recovery_Balance = 0.001 + float_recovery
	
	MIN_Stamina = 0.5
	
	base_stance()

func _ready() -> void:
	# get keys for debug label~
	S_keys = S.keys()
	HS_keys = HS.keys()
	
	HS_BODY_keys = HS_BODY.keys()
	HS_KNOCKOUT_keys = HS_KNOCKOUT.keys()
	
	# speeds roster~
	var add_speed:float = 0.08 # * 2.0
	
	to_block_anim_speed = base_to_block_anim_speed + add_speed * 2.0
	back_limb_anim_speed = base_back_limb_anim_speed + add_speed * 1.5
	jab_swing_anim_speed = base_jab_swing_anim_speed + add_speed
	cross_swing_anim_speed = base_cross_swing_anim_speed + add_speed
	cross_release_anim_speed = base_cross_release_anim_speed + add_speed * 2.5
	jab_release_anim_speed = base_jab_release_anim_speed + add_speed * 2.5
	uppercut_swing_anim_speed = base_uppercut_swing_anim_speed + add_speed * 1.2
	uppercut_release_anim_speed = base_uppercut_release_anim_speed + add_speed * 2.2
	stun_hands_anim_speed = base_stun_hands_anim_speed + add_speed * 1.3
	
	# setup HP bar~
	HP_BAR.reset(Boxer_name)
	
	base_stance()
	
	# Drag_Marker_EX_class / Drag_Arm_IK_EX_class
	Markers_ARR.push_back(Boxer_Marker)
	Markers_ARR.push_back(Body_Marker)
	Markers_ARR.push_back(R_Arm_Marker)
	Markers_ARR.push_back(R_Leg_Marker)
	Markers_ARR.push_back(Head_Marker)
	Markers_ARR.push_back(L_Leg_Marker)
	Markers_ARR.push_back(L_Arm_Marker)
	
	# old markers~
	Limbs_ARR.push_back(target_L_ARM)
	Limbs_ARR.push_back(target_L_LEG)
	Limbs_ARR.push_back(target_R_LEG)
	Limbs_ARR.push_back(target_Body)
	Limbs_ARR.push_back(target_Head)
	Limbs_ARR.push_back(target_R_ARM)
	
	# setup physics~
	PHYSICS.face_DIR = Boxer_side
	
	# old Hit Areas~
	Area_HEAD.area_entered.connect(Hit_Head)
	Area_BODY.area_entered.connect(Hit_Body)
	Area_BLOCK.area_entered.connect(Hit_Block)
	
	Area_HEAD.Boxer_side = Boxer_side
	Area_BODY.Boxer_side = Boxer_side
	Area_BLOCK.Boxer_side = Boxer_side
	Area_L_ARM.Boxer_side = Boxer_side
	Area_R_ARM.Boxer_side = Boxer_side
	
	if Boxer_side == Side_LEFT:
		# head sensor~
		Area_HEAD.collision_layer = G.hit_layer_L_Head
		Area_HEAD.collision_mask = G.hit_layer_R_Fist
		# body sensor~
		Area_BODY.collision_layer = G.hit_layer_L_Body
		Area_BODY.collision_mask = G.hit_layer_R_Fist
		# block sensor~
		Area_BLOCK.collision_layer = G.hit_layer_L_Block
		Area_BLOCK.collision_mask = G.hit_layer_R_Fist
		# L_ARM sensor~
		Area_L_ARM.collision_layer = G.hit_layer_L_Fist
		#Area_L_ARM.collision_mask = G.hit_layer_R_Head
		# R_ARM sensor~
		Area_R_ARM.collision_layer = G.hit_layer_L_Fist
		#Area_R_ARM.collision_mask = G.hit_layer_R_Head
	else:
		# head sensor~
		Area_HEAD.collision_layer = G.hit_layer_R_Head
		Area_HEAD.collision_mask = G.hit_layer_L_Fist
		# body sensor~
		Area_BODY.collision_layer = G.hit_layer_R_Body
		Area_BODY.collision_mask = G.hit_layer_L_Fist
		# block sensor~
		Area_BLOCK.collision_layer = G.hit_layer_R_Block
		Area_BLOCK.collision_mask = G.hit_layer_L_Fist
		# L_ARM sensor~
		Area_L_ARM.collision_layer = G.hit_layer_R_Fist
		#Area_L_ARM.collision_mask = G.hit_layer_L_Head
		# R_ARM sensor~
		Area_R_ARM.collision_layer = G.hit_layer_R_Fist
		#Area_R_ARM.collision_mask = G.hit_layer_L_Head
	
	Area_Switch(Area_BLOCK, false)
	Area_Switch(Area_L_ARM, false)
	Area_Switch(Area_R_ARM, false)
	
	var x_offset:float = 53.0 / 2.0
	var y_offset:float = 23.0 / 2.0
	for Marker_link:Drag_Marker_class in Limbs_ARR: # old markers set up~
		Marker_link.visible = false
		
		Marker_link.debug_draw = false
		Marker_link.debug_info = false
		
		var child_link:Label = Marker_link.get_child(0)
		child_link.pivot_offset = Vector2(x_offset, y_offset)
		#if Boxer_side == Side_RIGHT:
			#child_link.scale.x = Side_RIGHT
			#Marker_link.body_node.z_index = z_index_base - 5
		#else:
			#Marker_link.body_node.z_index = z_index_base
		#
		#if Marker_link is Drag_Arm_class:
			#(Marker_link as Drag_Arm_class).forearm.z_as_relative = false
			#(Marker_link as Drag_Arm_class).forearm.z_index = z_index_base + 7
		#
		#z_index_base += 10
	
	# Mouse_event_catcher
	call_deferred("Mouse_event_setup") # mouse click layer~
	
	# FIX z_idexes~ disabled here~
	#FIX_z_indexes()
	
	# debug elements~
	for Cross_Obj:Node2D in Cross_ARR:
		if Cross_Obj != null:
			Cross_Obj.visible = false
	
	# base values~
	base_to_block_anim_speed = to_block_anim_speed
	base_back_limb_anim_speed = back_limb_anim_speed
	base_jab_swing_anim_speed = jab_swing_anim_speed
	base_cross_swing_anim_speed = cross_swing_anim_speed
	base_cross_release_anim_speed = cross_release_anim_speed
	base_jab_release_anim_speed = jab_release_anim_speed
	base_uppercut_swing_anim_speed = uppercut_swing_anim_speed
	base_uppercut_release_anim_speed = uppercut_release_anim_speed
	base_stun_hands_anim_speed = stun_hands_anim_speed
	
	# setup Shadow~
	# Вычисляем базовое расстояние по X (или по модулю) при выпаде
	var head_global_pos: Vector2 = target_Head.body_node.global_position
	var body_global_pos: Vector2 = target_Body.body_node.global_position
	# Это расстояние по X — координата X головы и тела
	head_to_body_dist = abs(head_global_pos.x - body_global_pos.x)
	shadow_texture_width = Shadow.texture.get_width()
	base_visible_width = shadow_texture_width * Shadow_base_scale.x
	Shadow_base_scale_factor = Shadow_base_scale.x / 10.0
	
	# reinit ARM Conrollers` debug~
	L_ARM_Controller.vec_base = Vector2(112.47046661377, -0.08902979642153)
	L_ARM_Controller.vec_swing_cross = Vector2(65.9488754272461, 0.16757912933826)
	L_ARM_Controller.vec_release_cross = Vector2(189.288955688477, -0.18597264587879)
	
	R_ARM_Controller.vec_base = Vector2(95.3070831298828, 0.1051174774766)
	R_ARM_Controller.vec_swing_cross = Vector2(64.2282867431641, 0.63309115171432)
	R_ARM_Controller.vec_release_cross = Vector2(198.691543579102, -0.09577195346355)
	
# end of ready~

func Mouse_event_setup() -> void:
	#var new_catcher:Control = Control.new()
	for Marker_link:Drag_Marker_EX_class in Markers_ARR:
		Marker_link.Mouse_event_catcher = Mouse_event_catcher #(new_catcher as Mouse_Event_Catcher_class)#
		Marker_link.drag_state = Drag_Marker_EX_class.CATCH
	
	Mouse_event_catcher.mouse_default_cursor_shape = Control.CURSOR_ARROW

func FIX_z_indexes() -> void:
	for z_part_index:int in Z_PARTS_ARR.size():
		var Z_Part_Node:Node2D = Z_PARTS_ARR[z_part_index]
		Z_Part_Node.z_as_relative = false
		Z_Part_Node.z_index = z_index_base + z_part_index * 10

func change_Stamina(param_add_value:float) -> void:
	if FLAGS.exibition_mode:
		return
	Stamina += param_add_value
	Stamina = clampf(Stamina, MIN_Stamina, MAX)
	HP_BAR.set_Stamina(Stamina)

func change_Balance(param_add_value:float) -> void:
	Balance += param_add_value
	Balance = clampf(Balance, MIN, MAX)
	HP_BAR.set_Balance(Balance)

func Update_Shadow() -> void:
#func _draw() -> void:
	var head_x: float = Marker_Head_top.global_position.x - self.global_position.x
	var body_x: float = Marker_Body_bottom.global_position.x - self.global_position.x
	
	if Boxer_side < G.MIN:
		head_x *= -1.0
		body_x *= -1.0
	
	Shadow.position = Vector2((head_x + body_x) / 2.0, 0.0 - self.position.y - Shadow.offset.y)
	Shadow.scale = Vector2((base_visible_width + abs(head_x - body_x) * Shadow_base_scale_factor) / shadow_texture_width, Shadow_base_scale.y)

func _process(delta: float) -> void:
	#queue_redraw()
	
	if G.SLOW_MOTION.process_skip:
		return
	
	# recovery~
	if Stamina < MAX:
		change_Stamina(recovery_Stamina)
	if Balance < MAX:
		change_Balance(recovery_Balance) # 0.001
	
	# Physics~
	PHYSICS.update_physics(delta)
	PHYSICS.check_grounded()
	
	# Shadow~
	Update_Shadow()
	
	# knockout~
	if boxer_state == S.KNOCKOUT:
		#prints("INN~ _process : boxer_state == S.KNOCKOUT:")
		KNOCKOUT_event()
		if G.Debug_flag:
			_update_debug()
		return
	else:
		#if boxer_state == S.OFF:
			#return
		#
		#Shadow.position.x = 0.0
		pass
	
	#if Input.is_action_just_pressed("knockout") and PHYSICS.is_grounded:
		#if boxer_state == S.MAIN:
			#PHYSICS.apply_impulse_custom(Vector2(-40 * Boxer_side, -PHYSICS.jump_force))
			#STUN_event()
	#
	#if Input.is_action_just_pressed("test_HP"):
		#HP_BAR.CUT_HP_value(randi_range(1,10))
	
	# sensors~
	if body_sensor_recharge_delay > 0:
		body_sensor_recharge_delay -= 1
		if body_sensor_recharge_delay == 0:
			Area_Switch(Area_BODY, true)
	
	if block_sensor_recharge_delay > 0:
		block_sensor_recharge_delay -= 1
		if block_sensor_recharge_delay == 0:
			#Area_BLOCK.position.y += 10000.0
			Area_BLOCK.HOT_spot.disabled = false
			#Area_BLOCK.HOT_spot.scale.x = 1.0
	
	# Main state machine~
	match boxer_state:
		S.MAIN:
			# move boxer to his corner~
			if move_to_the_corner:
				boxer_state = S.TO_CORNER
				return
			
			var tmp_HP_val:float = HP_BAR.Real_HP
			tmp_HP_val += 1.0 * 0.01 # REC_multiplyer # boxer_data.recovery
			tmp_HP_val = clampf(tmp_HP_val, MIN, MAX)
			HP_BAR.Real_HP = tmp_HP_val
			
			target_L_ARM.stun_force = false # CROSS~
			target_R_ARM.stun_force = false # CROSS~
			
			if FLAGS.BLOCK: # BLOCK~
				if not BLOCK_is_enabled:
					_start_block()
					return
			
			if FLAGS.CROSS: # CROSS~
				boxer_state = S.CROSS
				cross_done = false
				_start_cross()
				return
			if FLAGS.JAB: # JAB~
				boxer_state = S.JAB
				jab_done = false
				_start_jab()
				return
			if FLAGS.UPPERCUT: # uppercut~
				uppercut_done = false
				_start_uppercut(uppercut_Hand_index)
				if uppercut_Hand_index == RIGHT_HAND:
					uppercut_Hand_index = LEFT_HAND
				else:
					uppercut_Hand_index = RIGHT_HAND
				return
		
		S.BLOCK:
			Block_delay -= 1
			if Block_delay == 0:
				boxer_state = S.BLOCK_OUT
		
		S.BLOCK_OUT:
			if L_hand_state == HS.OFF and R_hand_state == HS.OFF:
				BLOCK_is_enabled = false
				
				if FLAGS.BLOCK:
					BLOCK_is_enabled = true
				
				if not BLOCK_is_enabled:
					_stop_block()
					
					Area_Switch(Area_BLOCK, false)
					boxer_state = S.OFF
		
		S.OFF:
			if target_L_ARM.is_interpolating == false:
				if target_R_ARM.is_interpolating == false:
					#L_hand_state = HS.BASE
					#R_hand_state = HS.BASE
					boxer_state = S.MAIN
		
		S.GET_BACK:
			
			boxer_state = S.MAIN
		
		S.HURT_HIT:
			if body_state == HS_BODY.KNOCKOUT:
				boxer_state = S.OFF
				return
			
			if HEAD_Controller.is_in_base_state():
				boxer_state = S.MAIN
		
		S.TO_CORNER:
			# move to the own corner~
			if abs(PHYSICS.velocity.x) < 50.0:
				var in_corner_now:bool = true
				var dist_to_corner:float
				if Boxer_side == Side_LEFT:
					# check~
					if position.x > PHYSICS.Bound_Left:
						dist_to_corner = position.x - PHYSICS.Bound_Left
						if dist_to_corner > Rigid_Boxer_class.min_distance_to_corner:
							in_corner_now = false
				else:
					# check~
					if position.x < PHYSICS.Bound_Right:
						dist_to_corner = PHYSICS.Bound_Right - position.x
						if dist_to_corner > Rigid_Boxer_class.min_distance_to_corner:
							in_corner_now = false
				
				if not in_corner_now:
					# add impulse~
					PHYSICS.apply_impulse_custom(Vector2(-320.0 * Boxer_side, -60.0))
		
		S.STUN:
			if HP_BAR.stun_control:
				if Boxer_side == Side_LEFT:
					target_L_ARM.stun_force = Input.is_action_pressed("ui_right") # CROSS~
					target_R_ARM.stun_force = Input.is_action_pressed("ui_down") # CROSS~
			else:
				target_L_ARM.stun_force = false
				target_R_ARM.stun_force = false
			
			if HP_BAR.stun_Event_ == false:
				boxer_state = S.OFF
				
				return_Hands()
	
	#_update_head() - moved into Controller~
	#_update_body() - moved into Controller~
	_update_body()
	_update_hands()
	
	if G.Debug_flag:
		_update_debug()

func return_Hands() -> void:
	target_L_ARM.set_interpolation(target_L_ARM.position, LA_base, back_limb_anim_speed, MAX, Drag_Marker_class.EXP)
	L_hand_state = HS.GET_BACK
	target_R_ARM.set_interpolation(target_R_ARM.position, RA_base, back_limb_anim_speed, MAX, Drag_Marker_class.EXP)
	R_hand_state = HS.GET_BACK
	

# === БАЗОВАЯ СТОЙКА ===
func base_stance() -> void:
	# body~
	Body_Marker._reset_Marker() # to zero angle~
	# reset Body pos~
	Boxer_Marker.body_node.position = Vector2.ZERO
	# head
	HEAD_Controller.to_base() # reset~
	# left arm~
	L_ARM_Controller.to_base() # reset~
	R_ARM_Controller.to_base() # reset~
	#L_hand_state = HS.GET_BACK
	#L_Arm_Marker._reset_Marker(base_stance_L_Arm_vec.x, base_stance_L_Arm_vec.y)
	## right arm~
	#R_hand_state = HS.GET_BACK
	#R_Arm_Marker._reset_Marker(base_stance_R_Arm_vec.x, base_stance_R_Arm_vec.y)
	# legs~
	L_Leg_Marker._reset_Marker(base_stance_L_Leg_angle) # to zero angle~
	R_Leg_Marker._reset_Marker(base_stance_R_Leg_angle) # to zero angle~
	
	# shadow~
	Shadow.position = Vector2.ZERO # reset shadow pos/scale~
	Shadow.scale = Shadow_base_scale
	
	set_alpha_recursive(1.00)

func Area_Switch(param_Area:Area_Sensor_class, param_active:bool) -> void:
	param_Area.visible = param_active
	param_Area.is_enabled = param_active
	#param_Area.monitorable = param_active
	#param_Area.monitoring = param_active
	if param_active == false:
		if param_Area == Area_BODY:
			body_sensor_recharge_delay = body_sensor_recharge_delay_MAX
		#else:
			#if param_Area == Area_BLOCK:
				#block_sensor_recharge_delay = block_sensor_recharge_delay_MAX
	else:
		pass
		

# === ФУНКЦИИ УДАРОВ ===
func _start_cross() -> void:
	in_punch_state_now = S.CROSS
	# Левая рука в замах, правая в блок
	# LA - swing~
	#param_start_pos = target_L_ARM.position
	#param_final_pos = LA_swing_cross
	#target_L_ARM.set_interpolation(param_start_pos, param_final_pos, cross_swing_anim_speed * Stamina, MAX, Drag_Marker_class.EXP)
	## RA - to block
	#param_start_pos = target_R_ARM.position
	#param_final_pos = RA_block
	#target_R_ARM.set_interpolation(param_start_pos, param_final_pos, to_block_anim_speed * Stamina, MAX)
	## set state~
	#L_hand_state = HS.SWING
	#R_hand_state = HS.BLOCK
	
	
	L_ARM_Controller.to_SWING(cross_swing_anim_speed , Stamina)
	R_ARM_Controller.to_BLOCK(to_block_anim_speed , Stamina)

func _start_jab() -> void:
	in_punch_state_now = S.JAB
	# Левая рука в замах, правая в блок
	# RA - swing~
	param_start_pos = target_R_ARM.position
	param_final_pos = RA_swing_jab
	target_R_ARM.set_interpolation(param_start_pos, param_final_pos, jab_swing_anim_speed * Stamina, MAX, Drag_Marker_class.EXP)
	# LA - to block
	param_start_pos = target_L_ARM.position
	param_final_pos = LA_block
	target_L_ARM.set_interpolation(param_start_pos, param_final_pos, to_block_anim_speed * Stamina, MAX)
	# set state~
	R_hand_state = HS.SWING
	L_hand_state = HS.BLOCK

func _start_block() -> void:
	BLOCK_is_enabled = true
	boxer_state = S.BLOCK
	
	Block_delay = Block_delay_MAX
	
	if PHYSICS.is_grounded:
		PHYSICS.apply_impulse_custom(Vector2(-320 * Boxer_side, -PHYSICS.jump_force))
	
	target_L_ARM.set_interpolation(target_L_ARM.position, LA_block, to_block_anim_speed * Stamina, MAX)
	target_R_ARM.set_interpolation(target_R_ARM.position, RA_block, to_block_anim_speed * Stamina, MAX)
	L_hand_state = HS.BLOCK
	R_hand_state = HS.BLOCK
	
	Area_Switch(Area_BLOCK, true)

func _stop_block() -> void:
	target_L_ARM.set_interpolation(target_L_ARM.position, LA_base, back_limb_anim_speed * Stamina, MAX)
	target_R_ARM.set_interpolation(target_R_ARM.position, RA_base, back_limb_anim_speed * Stamina, MAX)
	L_hand_state = HS.OFF
	R_hand_state = HS.OFF

func _start_uppercut(hand: int) -> void:
	in_punch_state_now = S.UPPERCUT
	if hand == LEFT_HAND:
		target_L_ARM.set_interpolation(target_L_ARM.position, LA_windup_uppercut, uppercut_swing_anim_speed * Stamina, MAX)
		L_hand_state = HS.UPPERCUT
		target_R_ARM.set_interpolation(target_R_ARM.position, RA_block, to_block_anim_speed * Stamina, MAX) # RA to block
		R_hand_state = HS.BLOCK
	else:
		target_R_ARM.set_interpolation(target_R_ARM.position, RA_windup_uppercut, uppercut_swing_anim_speed * Stamina, MAX)
		R_hand_state = HS.UPPERCUT
		target_L_ARM.set_interpolation(target_L_ARM.position, LA_block, to_block_anim_speed * Stamina, MAX) # LA to block
		L_hand_state = HS.BLOCK
	
	boxer_state = S.UPPERCUT

# === ОБНОВЛЕНИЕ РУК ===
func _update_hands() -> void:
	return
	# === ЛЕВАЯ РУКА ===
	match L_hand_state:
		HS.BASE:
			pass
		
		HS.SWING:  # Замах для кросса
			if target_L_ARM.is_interpolating == false:
				# animation: HS.SWING is done~ 
				param_start_pos = target_L_ARM.position
				# LA_release_cross + rnd offset angle
				param_final_pos = calculate_final_arm_angle(LA_release_cross, target_L_ARM.body_node_local_pos)
				target_L_ARM.set_interpolation(param_start_pos, param_final_pos, cross_release_anim_speed * Stamina, MAX, Drag_Marker_class.KOEFF)
				
				PHYSICS.apply_impulse_custom(Vector2(300 * Boxer_side, -50)) # dash forward~
				
				Area_Switch(Area_L_ARM, true)
				
				change_Stamina(-Cross_cost)
				L_hand_state = HS.RELEASE # next state~
		
		HS.RELEASE:  # Выброс
			if target_L_ARM.is_interpolating == false:
				jitter_delay = jitter_delay_MAX
				#var body_node_pos:Vector2 = target_L_ARM.body_node_local_pos
				jitter_base_angle = target_L_ARM.Vector_angle# body_node_pos.angle_to_point(target_L_ARM.position)
				
				L_hand_state = HS.JITTER
		
		HS.JITTER:  # Подергивание
			if jitter_delay > 0:
				if jitter_delay > jitter_delay_CUT:
					var random_jitter_angle_offset:float = randf_range(jitter_MIN_angle, jitter_MAX_angle)
					target_L_ARM._rotate_to_angle(jitter_base_angle + random_jitter_angle_offset)
				
				jitter_delay -= 1
			else:
				# return to jitter_base_angle~
				target_L_ARM._rotate_to_angle(jitter_base_angle)
				
				param_start_pos = target_L_ARM.position
				param_final_pos = LA_base
				target_L_ARM.set_interpolation(param_start_pos, param_final_pos, back_limb_anim_speed * Stamina, MAX)
				
				Area_Switch(Area_L_ARM, false)
				
				L_hand_state = HS.GET_BACK
		
		HS.GET_BACK:
			if target_L_ARM.is_interpolating == false:
				
				L_hand_state = HS.OFF
				#move_to_base(target_R_ARM)
				boxer_state = S.OFF
		
		HS.BLOCK:
			if target_L_ARM.is_interpolating == false:
				
				L_hand_state = HS.OFF
		
		HS.UPPERCUT:  # Замах для апперкота
			if target_L_ARM.is_interpolating == false:
				PHYSICS.apply_impulse_custom(Vector2(380 * Boxer_side, -PHYSICS.jump_uppercut))
				
				var start_angle:float = target_L_ARM.Vector_angle
				var final_angle:float = start_angle - L_ARM_uppercut_angle # = deg_to_rad(125.0)
				target_L_ARM.set_radial_interpolation(final_angle, uppercut_release_anim_speed * Stamina, MAX, Drag_Marker_class.NONE)
				
				Area_Switch(Area_L_ARM, true)
				
				change_Stamina(-Uppercut_cost)
				L_hand_state = HS.RADIAL
		
		HS.RADIAL:  # Выброс апперкота
			#prints("target_L_ARM.Vector_angle = ", (target_L_ARM.Vector_angle))
			if target_L_ARM.is_interpolating == false:
				jitter_delay = jitter_delay_MAX
				var body_node_pos:Vector2 = target_L_ARM.body_node_local_pos
				jitter_base_angle = body_node_pos.angle_to_point(target_L_ARM.position)
				
				L_hand_state = HS.JITTER
		
		HS.OFF:
			pass
	
	# === ПРАВАЯ РУКА ===
	match R_hand_state:
		HS.BASE:
			pass
		
		HS.SWING:  # Замах для джеба
			if target_R_ARM.is_interpolating == false: # motion is ended~
				# animation: HS.SWING is done~ 
				param_start_pos = target_R_ARM.position
				# RA_release_jab + rnd offset angle
				param_final_pos = calculate_final_arm_angle(RA_release_jab, target_R_ARM.body_node_local_pos)
				target_R_ARM.set_interpolation(param_start_pos, param_final_pos, jab_release_anim_speed * Stamina, MAX, Drag_Marker_class.KOEFF) #Drag_Marker_class.KOEFF
				
				PHYSICS.apply_impulse_custom(Vector2(380 * Boxer_side, -50)) # dash forward~
				
				Area_Switch(Area_R_ARM, true)
				
				change_Stamina(-Jab_cost)
				R_hand_state = HS.RELEASE # next state~
		
		HS.RELEASE:  # Выброс
			if target_R_ARM.is_interpolating == false: # motion is ended~
				jitter_delay = jitter_delay_MAX
				var body_node_pos:Vector2 = target_R_ARM.body_node_local_pos
				jitter_base_angle = body_node_pos.angle_to_point(target_R_ARM.position)
				
				R_hand_state = HS.JITTER
		
		HS.JITTER:  # Подергивание
			if jitter_delay > 0:
				if jitter_delay > jitter_delay_CUT:
					var random_jitter_angle_offset:float = randf_range(jitter_MIN_angle, jitter_MAX_angle)
					target_R_ARM._rotate_to_angle(jitter_base_angle + random_jitter_angle_offset)
				
				jitter_delay -= 1
			else:
				# return to jitter_base_angle~
				target_R_ARM._rotate_to_angle(jitter_base_angle)
				
				param_start_pos = target_R_ARM.position
				param_final_pos = RA_base
				target_R_ARM.set_interpolation(param_start_pos, param_final_pos, back_limb_anim_speed * Stamina, MAX)
				
				Area_Switch(Area_R_ARM, false)
				
				R_hand_state = HS.GET_BACK
		
		HS.GET_BACK:
			if target_R_ARM.is_interpolating == false: # motion is ended~
				
				R_hand_state = HS.OFF
				#move_to_base(target_L_ARM)
				boxer_state = S.OFF
		
		HS.BLOCK:
			if target_R_ARM.is_interpolating == false: # motion is ended~
				
				R_hand_state = HS.OFF
		
		HS.UPPERCUT:
			if target_R_ARM.is_interpolating == false: # motion is ended~
				PHYSICS.apply_impulse_custom(Vector2(380 * Boxer_side, -PHYSICS.jump_uppercut))
				
				var start_angle:float = target_R_ARM.Vector_angle
				var final_angle:float = start_angle - R_ARM_uppercut_angle
				target_R_ARM.set_radial_interpolation(final_angle, uppercut_release_anim_speed * Stamina, MAX, Drag_Marker_class.EXP)
				
				Area_Switch(Area_R_ARM, true)
				
				change_Stamina(-Uppercut_cost)
				R_hand_state = HS.RADIAL
		
		HS.RADIAL:  # Выброс апперкота
			if target_R_ARM.is_interpolating == false:
				jitter_delay = jitter_delay_MAX
				var body_node_pos:Vector2 = target_R_ARM.body_node_local_pos
				jitter_base_angle = body_node_pos.angle_to_point(target_R_ARM.position)
				
				R_hand_state = HS.JITTER
		
		HS.OFF:
			pass

# === ОБНОВЛЕНИЕ ТЕЛА ===
func _update_body() -> void:
	match body_state:
		HS_BODY.BASE:
			pass
		HS_BODY.STUN:
			body_Koeff += body_speed * body_Koeff_dir
			body_Koeff = clampf(body_Koeff, MIN, MAX)
			var body_angle: float = lerpf(body_MIN_angle, body_MAX_angle, body_Koeff)
			target_Body._rotate_to_angle(body_angle)
			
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
			target_Body._rotate_to_angle(body_angle)
			
			if body_Koeff == MAX:
				body_state = HS_BODY.BASE
				
				return_Hands()
				#boxer_state = S.GET_BACK

func Hit_Head(param_Sensor:Area_Sensor_class) -> void: # enter here from signal event~
	if not param_Sensor:
		return
	if not param_Sensor.is_enabled:
		return
	if boxer_state == S.BLOCK_OUT:
		# Hit Block~
		return
	
	if param_Sensor.is_arm:
		if param_Sensor.Boxer_side != Boxer_side: # if : opponent~
			#prints(Boxer_name," : Hit_Head : / is_arm: ",param_Sensor.is_arm," / Boxer_link : ", param_Sensor.Boxer_link.Boxer_name)
			if HEAD_Controller.is_in_base_state():
				var other_Boxer_link:Rigid_Boxer_class = param_Sensor.Boxer_link
				if other_Boxer_link.boxer_state == S.UPPERCUT:
					HURT_Head(true) # fly up in the air if hitted by uppercut~
				else:
					HURT_Head() # DO NOT: fly up in the air if hitted by cross/jab~
				Deal_Damage(5)
				
				G.GAME_MANAGER.MATCH_PROCESS.Add_statistics(self)

func Hit_Body(param_Sensor:Area_Sensor_class) -> void:
	if not param_Sensor:
		return
	if not param_Sensor.is_enabled:
		return
	if boxer_state == S.BLOCK_OUT:
		# Hit Block~
		return
	
	if param_Sensor.is_arm:
		if param_Sensor.Boxer_side != Boxer_side:
			if boxer_state == S.MAIN:
				#prints(Boxer_name," : Hit_Body : / is_arm: ",param_Sensor.is_arm," / Boxer_link : ", param_Sensor.Boxer_link.Boxer_name)
				#Deal_Damage(5)
				
				param_Sensor.Boxer_link.PHYSICS.velocity.x += Boxer_side * 20.0
				
				HURT_Body()

func Hit_Block(param_Sensor:Area_Sensor_class) -> void:
	if not param_Sensor:
		return
	if not param_Sensor.is_enabled:
		return
	if boxer_state != S.BLOCK_OUT:
		# Hit Block~
		return
	
	if param_Sensor.is_arm:
		if param_Sensor.Boxer_side != Boxer_side:
			if boxer_state == S.BLOCK_OUT:
				PHYSICS.apply_impulse_custom(Vector2(-80 * Boxer_side, -80.0))
				
				# stop oppnent's hand~
				var other_Boxer_link:Rigid_Boxer_class = param_Sensor.Boxer_link
				#if other_Boxer_link.boxer_state == S.UPPERCUT:
				if param_Sensor.arm_type == G.ARM.LEFT:
					other_Boxer_link.L_hand_state = HS.JITTER
					other_Boxer_link.target_L_ARM.is_interpolating = false
					other_Boxer_link.jitter_delay = 0
					other_Boxer_link.jitter_base_angle = other_Boxer_link.target_L_ARM.Vector_angle
				else:
					other_Boxer_link.R_hand_state = HS.JITTER
					other_Boxer_link.target_R_ARM.is_interpolating = false
					jitter_delay = 0
					other_Boxer_link.jitter_delay = 0
					other_Boxer_link.jitter_base_angle = other_Boxer_link.target_R_ARM.Vector_angle
				
				#Area_BLOCK.HOT_spot.size = Vector2.ZERO #.x = 0.01
				Area_BLOCK.HOT_spot.disabled = true
				block_sensor_recharge_delay = block_sensor_recharge_delay_MAX
				
				#Area_BODY.set_deferred("monitoring", false)
				#Area_BODY.set_deferred("monitoring", true)
				
				#prints(Boxer_name," : Hit_Block : / is_arm: ",param_Sensor.is_arm," / Boxer_link : ", param_Sensor.Boxer_link.Boxer_name)

func Deal_Damage(param_DMG:int) -> void:
	var oppo_Boxer_link:Rigid_Boxer_class
	var Balance_DMG:float = MIN
	if Boxer_side == Side_LEFT:
		# is player~
		oppo_Boxer_link = G.GAME_MANAGER.Boxer_LEFT
	else:
		# is AI~
		oppo_Boxer_link = G.GAME_MANAGER.Boxer_RIGHT
	
	# DEAL~ damage~ to Balance~ - if Balance is lower than~ MIN_Balance - go to KNOCKOUT~
	var float_STR:float = float(oppo_Boxer_link.boxer_data.strength) / 100.0
	Balance_DMG = Uppercut_cost + float_STR  + 0.35
	
	change_Balance(-Balance_DMG)
	
	HP_BAR.CUT_HP_value(param_DMG)
	var Head_pos:Vector2 = head_sprite.global_position
	Head_pos.y -= 40.0
	var DAMAGE_factor:float = 0.5
	G.PARTICLES_SERVER.Create_Particles_STACK(Head_pos, 12, DAMAGE_factor, Boxer_side)
	
	# STUN~
	if Balance < MIN_Balance:
		# check if is in stun state already~
		if body_state == HS_BODY.STUN:
			# start KNOCKOUT~
			_start_KNOCKOUT()
		else:
			STUN_event()

func HURT_Head(param_Uppercut_impulse:bool = false) -> void:
	#HEAD_Controller.HURT_Head()
	
	if param_Uppercut_impulse:
		PHYSICS.apply_impulse_custom(Vector2(-60.0 * Boxer_side, -PHYSICS.jump_uppercut))
	else:
		PHYSICS.apply_impulse_custom(Vector2(-60.0 * Boxer_side, 0.0))
	
	Area_Switch(Area_HEAD, false)
	
	# set_radial_interpolation(param_final_angle:float, param_speed:float, param_target_Koeff:float, param_multiplyer:int = NONE) -> void:
	#target_Head.set_radial_interpolation(head_hurt_angle, head_speed, MAX, Drag_Marker_class.EXP)
	#HEAD_Controller.head_state = HEAD_Controller_class.S.HURT_BACK
	
	HEAD_Controller.Bounce_upwards()
	
	boxer_state = S.HURT_HIT

func HURT_Body() -> void:
	PHYSICS.apply_impulse_custom(Vector2(-20 * Boxer_side, 0.0))
	Area_Switch(Area_BODY, false)
	#head_state = HS_HEAD.HURT_BACK
	

# === STUN EVENT ===
func STUN_event() -> void:
	prints("STUN_event >")
	
	# apply impulse~
	var Impulse_vec:Vector2 = Vector2(Boxer_side * 200.0, -80.0)
	PHYSICS.apply_impulse_custom(Impulse_vec)
	
	HP_BAR.Start_STUN_Event(self.position.x + 120, target_Head.body_node.global_position.y)
	
	# create~ STUN Logo~
	var New_STUN_Logo:Stun_Popup_class = G.STUN_Logo_SRC.instantiate() as Stun_Popup_class
	var logo_pos:Vector2 = head_sprite.global_position
	New_STUN_Logo.position = logo_pos
	
	# define Logo type~ debug ~ use random~
	var random_value:int = randi_range(0,1)
	if random_value == 0:
		New_STUN_Logo.STUN_Logo.texture = G.TEX.Stun_logo
	else:
		New_STUN_Logo.STUN_Logo.texture = G.TEX.Flash_logo
		
	var parent_link:Control = self.get_parent().get_parent() as Control
	parent_link.add_child(New_STUN_Logo)
	
	#~ move head up~ and backward~
	HURT_Head()
	
	stun_bounce_counter = stun_bounce_counter_MAX
	
	body_current_angle = body_base_angle  
	body_Koeff = 0.5
	body_Koeff_dir = -1.0
	
	boxer_state = S.STUN
	
	body_state = HS_BODY.STUN
	# LA - stun
	param_start_pos = target_L_ARM.position
	param_final_pos = LA_stun
	target_L_ARM.set_interpolation(param_start_pos, param_final_pos, to_block_anim_speed, MAX) #, Drag_Marker_class.EXP
	# RA - stun
	param_start_pos = target_R_ARM.position
	param_final_pos = RA_stun
	target_R_ARM.set_interpolation(param_start_pos, param_final_pos, to_block_anim_speed, MAX)
	
	# set state~
	L_hand_state = HS.STUN
	R_hand_state = HS.STUN

func _start_KNOCKOUT() -> void:
	prints("STUN_event >> _start_KNOCKOUT() > HS_BODY.KNOCKOUT !!!")
	
	HP_BAR.Stop_STUN_Event()
	
	Create_Kappa()
	
	target_Body.set_radial_interpolation(KO_body_angle_ph1, KO_speed_ph1, MAX, Drag_Marker_class.EXP)
	target_Head.set_radial_interpolation(KO_head_angle_ph1, KO_speed_ph1, MAX, Drag_Marker_class.NONE)
	target_R_LEG.set_radial_interpolation(KO_R_Leg_angle_ph1, KO_speed_ph1, MAX, Drag_Marker_class.NONE)
	target_L_LEG.set_radial_interpolation(KO_L_Leg_angle_ph1, KO_speed_ph1, MAX, Drag_Marker_class.NONE)
	
	var current_R_Arm_pos:Vector2 = target_R_ARM.body_node.position
	var current_L_Arm_pos:Vector2 = target_L_ARM.body_node.position
	var body_angle:float = KO_body_angle_ph1
	target_R_ARM.set_interpolation(current_R_Arm_pos.rotated(target_R_ARM.Vector_angle), KO_R_Arm_pos_ph1.rotated(body_angle), KO_speed_ph1, MAX, Drag_Marker_class.EXP)
	target_L_ARM.set_interpolation(current_L_Arm_pos.rotated(target_L_ARM.Vector_angle), KO_L_Arm_pos_ph1.rotated(body_angle), KO_speed_ph1, MAX, Drag_Marker_class.EXP)
	
	boxer_state = S.KNOCKOUT
	body_state = HS_BODY.OFF
	HEAD_Controller.to_KNOCKOUT()
	L_hand_state = HS.OFF
	R_hand_state = HS.OFF
	
	knockout_state = HS_KNOCKOUT.PHASE_I
	body_offset_Koeff = G.MIN
	
	# Flash~ BlackberryWite
	G.SLOW_MOTION.perform_Stun_event()
	
	var Boxer_at_feet:Rigid_Boxer_class
	if G.GAME_MANAGER.Boxer_LEFT == self:
		Boxer_at_feet = G.GAME_MANAGER.Boxer_RIGHT
	else:
		Boxer_at_feet = G.GAME_MANAGER.Boxer_LEFT
	
	Boxer_at_feet.Move_to_the_Corner() # move opponent to his corner~

func KNOCKOUT_event() -> void:
	# state machine~
	
	# Boxer is falling~ use check_summ to determine if motion is stopped~
	check_summ = 6
	
	if not target_Body.is_interpolating:
		check_summ -= 1
		if not target_Head.is_interpolating:
			check_summ -= 1
			if not target_R_LEG.is_interpolating:
				check_summ -= 1
				if not target_L_LEG.is_interpolating:
					check_summ -= 1
					if not target_R_ARM.is_interpolating:
						check_summ -= 1
						if not target_L_ARM.is_interpolating:
							check_summ -= 1
	
	#enum HS_KNOCKOUT{ PHASE_I, PHASE_II, PHASE_III, OFF }
	#var knockout_state:int = HS_KNOCKOUT.OFF
	match knockout_state:
		HS_KNOCKOUT.PHASE_I:
			# throw hands in the air (also left leg goes up)
			if check_summ == 0: # faliing is done = ended~
				target_Body.set_radial_interpolation(KO_body_angle_ph2, KO_speed_ph2, MAX, Drag_Marker_class.EXP)
				target_Head.set_radial_interpolation(KO_head_angle_ph2, KO_speed_ph2, MAX, Drag_Marker_class.NONE)
				target_R_LEG.set_radial_interpolation(KO_R_Leg_angle_ph2, KO_speed_ph2, MAX, Drag_Marker_class.NONE)
				target_L_LEG.set_radial_interpolation(KO_L_Leg_angle_ph2, KO_speed_ph2, MAX, Drag_Marker_class.NONE)
				
				var current_R_Arm_pos:Vector2 = target_R_ARM.get_body_node_local_pos()
				var current_L_Arm_pos:Vector2 = target_L_ARM.get_body_node_local_pos()
				target_R_ARM.set_interpolation(current_R_Arm_pos.rotated(target_R_ARM.Vector_angle), KO_R_Arm_pos_ph2, KO_speed_ph2, MAX, Drag_Marker_class.EXP)
				target_L_ARM.set_interpolation(current_L_Arm_pos.rotated(target_L_ARM.Vector_angle), KO_L_Arm_pos_ph2, KO_speed_ph2, MAX, Drag_Marker_class.EXP)
				
				knockout_state = HS_KNOCKOUT.PHASE_II
				return
		
		HS_KNOCKOUT.PHASE_II:
			# continue falling~ hands goes along the body, dby goes Up! shift~
			if body_offset_Koeff < G.MAX:
				body_offset_Koeff += KO_speed_ph2
				body_offset_Koeff = clampf(body_offset_Koeff, G.MIN, G.MAX)
				
				target_Body.body_node.position.y = lerpf(body_offset_MIN, body_offset_MAX, body_offset_Koeff)
			
			if check_summ == 0: # faliing is done = ended~
				target_Body.set_radial_interpolation(KO_body_angle_ph3, KO_speed_ph3, MAX, Drag_Marker_class.EXP)
				target_Head.set_radial_interpolation(KO_head_angle_ph3, KO_speed_ph3, MAX, Drag_Marker_class.NONE)
				target_R_LEG.set_radial_interpolation(KO_R_Leg_angle_ph3, KO_speed_ph3, MAX, Drag_Marker_class.NONE)
				target_L_LEG.set_radial_interpolation(KO_L_Leg_angle_ph3, KO_speed_ph3, MAX, Drag_Marker_class.NONE)
				
				var current_R_Arm_pos:Vector2 = target_R_ARM.get_body_node_local_pos()
				var current_L_Arm_pos:Vector2 = target_L_ARM.get_body_node_local_pos()
				target_R_ARM.set_interpolation(current_R_Arm_pos, KO_R_Arm_pos_ph3, KO_speed_ph3, MAX, Drag_Marker_class.EXP)
				target_L_ARM.set_interpolation(current_L_Arm_pos, KO_L_Arm_pos_ph3, KO_speed_ph3, MAX, Drag_Marker_class.EXP)
				
				knockout_state = HS_KNOCKOUT.PHASE_III
				return
				
		HS_KNOCKOUT.PHASE_III:
			# boxer trys to get up - little movement~
			if check_summ == 0: # faliing is done = ended~
				# show referee~
				G.GAME_MANAGER.MATCH_PROCESS.Show_Referee(true, true)
				G.GAME_MANAGER.MATCH_PROCESS.REFEREE.Boxer_at_Knockdown = self
				
				boxer_state = S.OFF
				
				knockout_state = HS_KNOCKOUT.OFF

func Move_to_the_Corner() -> void:
	#base_stance()
	return_Hands()
	
	move_to_the_corner = true
	
	Area_Switch(Area_L_ARM, false)
	Area_Switch(Area_R_ARM, false)
	
	boxer_state = S.TO_CORNER

func Stop_Corner_Movement() -> void:
	move_to_the_corner = false

# calculate final arm angle~
func calculate_final_arm_angle(param_final_pos_val:Vector2, param_body_node_pos:Vector2) -> Vector2:
	var distance_val:float = param_body_node_pos.distance_to(param_final_pos_val)
	var final_angle:float = param_body_node_pos.angle_to_point(param_final_pos_val)
	var rnd_angle_offset:float = randf_range(accuracy_MIN_angle, accuracy_MAX_angle)
	final_angle += rnd_angle_offset
	var new_shifted_vec:Vector2 = Vector2.RIGHT.rotated(final_angle) * distance_val
	
	return param_body_node_pos + new_shifted_vec

func move_to_base(param_Hand:Drag_Marker_class) -> void:
	param_start_pos = param_Hand.position
	if param_Hand == target_L_ARM:
		param_final_pos = RA_base
		L_hand_state = HS.GET_BACK
	else:
		param_final_pos = LA_base
		R_hand_state = HS.GET_BACK
	param_Hand.set_interpolation(param_start_pos, param_final_pos, back_limb_anim_speed, MAX)

# === ОТЛАДКА ===
func _update_debug() -> void:
	if Boxer_side == Side_LEFT:
		Debug_Label.text = "Side_LEFT: boxer_state = " + str(S_keys[boxer_state]) + " / x_pos = " + str(position.x)
		Debug_Label.text += "\nL_hand_state = " + str(HS_keys[L_hand_state]) + " / R_hand_state = " + str(HS_keys[R_hand_state])
		Debug_Label.text += "\nhead_state = " + str(HEAD_Controller.get_str_state()) + " / check_summ = " + str(check_summ) + " / knockout_state = " + str(HS_KNOCKOUT_keys[knockout_state])
		Debug_Label.text += "\nbody_state = " + str(BODY_Controller.get_str_state()) + " / body_angle: " + str(Body_Marker.Vector_angle)

func Create_Kappa() -> void:
		# create Kappa at mouse position~
		var Kappa_new:Kappa_class = G.Kappa_SRC.instantiate() as Kappa_class
		Kappa_new.position = head_sprite.global_position
		var x_dir:float = Boxer_side
		Kappa_new.launch(Vector2(randf_range(200.0, 400.0) * x_dir, -200 + randf_range(-100.0, -200.0)), 3.0 + randf_range(0.0, 3.0))  # вверх-вправо, быстрое вращение
		G.GAME_MANAGER.MATCH_PROCESS.AREA.add_child(Kappa_new)

## Изменяет альфа-канал (modulate.a) для всех вложенных CanvasItem внутри Node2D
## parent_node - корневой узел, чьих потомков нужно обойти
## alpha - значение прозрачности от 0.0 до 1.0
func set_alpha_recursive(alpha: float) -> void:
	# Проходим по всем детям текущего узла
	for child:Sprite2D in Alpha_GROUP_ARR:
		# Если ребёнок - CanvasItem (имеет modulate) - применяем
		child.self_modulate.a = alpha
		
		if child.material is ShaderMaterial:
			child.material.set_shader_parameter("MODULATE", child.self_modulate)
