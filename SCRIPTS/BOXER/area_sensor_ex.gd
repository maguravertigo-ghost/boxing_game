## new take of Area_Sensor_class ~
@icon("res://ASSETS/ICONS/icon_area_sensor.png")
class_name Area_Sensor_EX_class
extends Node2D

var self_position:Vector2 = Vector2.ZERO
enum { NONE, LEFT_ARM, RIGHT_ARM, IS_HEAD, IS_BODY, IS_BLOCK }

@export var Boxer_link:Rigid_Boxer_class
@export var Opponent_link:Rigid_Boxer_class

@export var sensor_Radius:float = 22.0
@export var Base_Color:Color = Color.RED
var Contour_Color:Color = Color.RED
var Base_alpha:float = 0.65

@export var recharge_delay_MAX:int = 15
var recharge_delay:int = 0
var is_recharging_now:bool = false

@export_enum("None", "Left_Arm", "Right_Arm", "is_Head", "is_Body", "is_BLOCK") var self_type:int = NONE
var is_arm:bool = false

var Collision_STACK:Array = []
var Radius_Summ_STACK:Array = []

var redraw_counter:int = 0
var debug_draw:bool = true
var is_enabled:bool = false

# init~
func _ready() -> void:
	# set up color~
	Contour_Color = Base_Color
	Base_Color.a = Base_alpha
	
	# define is it a hand or other body sensor~
	if self_type == LEFT_ARM or self_type == RIGHT_ARM:
		is_arm = true
	
	is_enabled = false
	redraw_counter = 0
	
	# debug~ remove area & shape~
	if self.get_child_count() > 0:
		get_child(0).queue_free()

# setup~ later~ when we have an opponent~
func set_up_sensor_by_Opponent_link(param_opponent:Rigid_Boxer_class) -> void:
	Opponent_link = param_opponent # get link~
	if is_arm:
		Collision_STACK.push_back(param_opponent.Area_HEAD)
		Radius_Summ_STACK.push_back(self.sensor_Radius + param_opponent.Sensor_HEAD.sensor_Radius)
		Collision_STACK.push_back(param_opponent.Area_BODY)
		Radius_Summ_STACK.push_back(self.sensor_Radius + param_opponent.Sensor_BODY.sensor_Radius)
		Collision_STACK.push_back(param_opponent.Area_BLOCK)
		Radius_Summ_STACK.push_back(self.sensor_Radius + param_opponent.Sensor_BLOCK.sensor_Radius)
	else:
		Collision_STACK.push_back(param_opponent.Area_L_ARM)
		Radius_Summ_STACK.push_back(self.sensor_Radius + param_opponent.Sensor_L_ARM.sensor_Radius)
		Collision_STACK.push_back(param_opponent.Area_R_ARM)
		Radius_Summ_STACK.push_back(self.sensor_Radius + param_opponent.Sensor_R_ARM.sensor_Radius)
	
	is_enabled = true

# process`
func _process(_delta: float) -> void:
	if is_recharging_now:
		if recharge_delay_MAX > 0:
			if recharge_delay == recharge_delay_MAX:
				is_ON()
			else:
				recharge_delay += 1
	else:
		if is_enabled:
			# check for collisions~
			if Opponent_link != null:
				var is_collided:bool = false
				var self_global_pos:Vector2 = self.global_position
				var Collided_with_sensor:Area_Sensor_EX_class
				for index:int in Collision_STACK.size():
					var Sensor_link:Area_Sensor_EX_class = Collision_STACK[index]
					var dist:float = self_global_pos.distance_to(Sensor_link.global_position)
					var Radius_Summ:float = Radius_Summ_STACK[index]
					# if dist is less than both radius summ:
					if dist < Radius_Summ:
						is_collided = true
						Collided_with_sensor = Sensor_link
						continue # break for-loop~
				
				if is_collided:
					if is_arm: # self type is ARM~
						match self_type:
							LEFT_ARM:
								match Collided_with_sensor.self_type:
									IS_BLOCK:
										# self LEFT arm hits the Opponent's BLOCK~
										prints(Boxer_link.name + "# self LEFT arm hits the Opponent's BLOCK~")
										pass
									IS_BODY:
										# self LEFT arm hits the Opponent's BODY~
										prints(Boxer_link.name + "# self LEFT arm hits the Opponent's BODY~")
										pass
									IS_HEAD:
										# self LEFT arm hits the Opponent's HEAD~
										prints(Boxer_link.name + "# self LEFT arm hits the Opponent's HEAD~")
										pass
							RIGHT_ARM:
								match Collided_with_sensor.self_type:
									IS_BLOCK:
										# self RIGHT arm hits the Opponent's BLOCK~
										prints(Boxer_link.name + "# self RIGHT arm hits the Opponent's BLOCK~")
										pass
									IS_BODY:
										# self RIGHT arm hits the Opponent's BODY~
										prints(Boxer_link.name + "# self RIGHT arm hits the Opponent's BODY~")
										pass
									IS_HEAD:
										# self RIGHT arm hits the Opponent's HEAD~
										prints(Boxer_link.name + "# self RIGHT arm hits the Opponent's HEAD~")
										pass
					else: # self type is head/body/block~
						match self_type:
							IS_BLOCK:
								if Collided_with_sensor.is_arm:
									# Opponent arm hits the BLOCK~
									prints(Boxer_link.name + "# Opponent arm hits the BLOCK~")
									pass
							IS_HEAD:
								if Collided_with_sensor.is_arm:
									# Opponent arm hits the HEAD~
									prints(Boxer_link.name + "# Opponent arm hits the HEAD~")
									pass
							IS_BODY:
								if Collided_with_sensor.is_arm:
									# Opponent arm hits the BODY~
									prints(Boxer_link.name + "# Opponent arm hits the BODY~")
									pass
		
		if debug_draw:
			if redraw_counter == 0:
				queue_redraw()

# utils~
func is_OFF(param_recharge:bool = false) -> void:
	redraw_counter = 0
	is_enabled = false
	if param_recharge:
		if recharge_delay_MAX > 0:
			recharge_delay = 0
			is_recharging_now = true

func is_ON() -> void:
	redraw_counter = 0
	is_enabled = true

# debug~
func _draw() -> void:
	if not G.DEBUG_DRAW:
		return
	if is_enabled:
		draw_circle(self_position, sensor_Radius, Contour_Color, false, 1.5)
		draw_circle(self_position, sensor_Radius, Base_Color, true)
	
	redraw_counter += 1
