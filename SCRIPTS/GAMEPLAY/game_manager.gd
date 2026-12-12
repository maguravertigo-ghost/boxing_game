## Command scenarion - main game logic~
class_name GAME_MANAGER_class
extends Node

@export var Gym_walls:TextureRect
@export var Crowd:TextureRect
@export var Ring:TextureRect

@export var Boxer_LEFT:Rigid_Boxer_class
@export var Boxer_RIGHT:Rigid_Boxer_class
var BOXERS_STACK:Array[Rigid_Boxer_class]
# to position : MIDDLE_BOXER~
@export var CX:Control

@export var MATCH_MODE:Panel
@export var MATCH_HUD:MarginContainer
@export var MATCH_PROCESS:MATCH_PROCESS_class

@export var Marker_Trainer_cx:Control
@export var Marker_Trainer_L:Control

@export var Blackberry_WHITE:ColorRect
@export var Blackberry_BLACK:ColorRect

@export var NPC_HUD_link:NPC_HUD_class

@export var Pause_bttn:Pause_bttn_class

enum HS{ LOADING, MAIN_MENU, CAREER_START, SETTINGS, HALL_OF_FAME, CHOOSE_FIGHTER, CHOOSE_TRAINER, MANAGER_ROOM, RATING_ROOM, TRAINING_ROOM, DRESS_ROOM, MATCH_ROOM, OFF }
var HS_keys:Array = HS.keys()
enum { LOADING, MAIN_MENU, CAREER_START, SETTINGS, HALL_OF_FAME, CHOOSE_FIGHTER, CHOOSE_TRAINER, MANAGER_ROOM, RATING_ROOM, TRAINING_ROOM, DRESS_ROOM, MATCH_ROOM, OFF }
var state:int = LOADING

# blackberry~
var MIN:float = 0.0
var MAX:float = 1.0

enum BL{ OFF, FADE_IN, FADE_OUT }
var blackberry_state:int = BL.OFF
#enum BL_evt{ OFF, SHOW, HIDE }
#var blackberry_event:int = BL_evt.OFF

var _bl_Koeff_:float = MIN
var _bl_speed:float = 0.075

var current_HUD:int = -1
var new_HUD:int = -1
@export var HUD_STACK_ARR:Array[Base_HUD_class] = []

var hidden_boxers_count:int = 0
var one_fight_flag:bool = false

func _ready() -> void:
	G.GAME_MANAGER = self
	# Game Manager - main game processor - operates HUD elements - windows~ / HUDs
	
	G.NPC_HUD = NPC_HUD_link # hyperlink~ create - before we reach NPC_HUD itself in scene tree~
	G.NPC_HUD.visible = false
	G.NPC_HUD.Disabled()
	
	G.Blackberry_WHITE = Blackberry_WHITE
	G.Blackberry_BLACK = Blackberry_BLACK
	
	G.Blackberry_WHITE.modulate.a = MIN
	
	MATCH_PROCESS.Disabled()
	
	BOXERS_STACK.push_back(Boxer_LEFT)
	BOXERS_STACK.push_back(Boxer_RIGHT)
	
	var players_ARR:Array[Rigid_Boxer_class] = []
	players_ARR.push_back(Boxer_LEFT)
	players_ARR.push_back(Boxer_RIGHT)
	
	# fill aray~
	var children_ARR:Array = get_children()
	for Boxer_DATA_Obj:Boxer_DATA_class in children_ARR:
		G.BOXERS_DATA.push_back(Boxer_DATA_Obj)
		var name_str_val:String = Boxer_DATA_Obj.name
		Boxer_DATA_Obj.path_name = name_str_val
		
		var condition_A:String = Boxer_DATA_Obj.condition_A
		if condition_A.contains("Unlock with"):
			# Unlock with 40 career points
			var cut_string:String = condition_A.trim_suffix(" career points")
			cut_string = cut_string.trim_prefix("Unlock with ")
			var extract_value:int = int(cut_string)
			Boxer_DATA_Obj.points_cost = extract_value
		# win_novice / win_pro
		var condition_B:String = Boxer_DATA_Obj.condition_B
		if condition_B.contains("pro mode"):
			Boxer_DATA_Obj.win_pro = true
		else:
			if condition_B.contains("novice mode"):
				Boxer_DATA_Obj.win_novice = true
		#Boxer_DATA_Obj._name = name_str_val.replace("_", " ")
	
	prints("G.BOXERS_DATA - contains : ",G.BOXERS_DATA.size()," boxers")
	
	Switch_MATCH_MODE(false)
	Switch_GYM_MODE(true)
	
	# Create debug Career at:
	#G.PLAYER_DATA.Start_Career()
	
	Disable_ALL()
	
	current_HUD = MAIN_MENU
	new_HUD = MAIN_MENU
	#Operate_with_HUD()
	#HUD_Switch(CAREER_START)
	
	blackberry_state = BL.FADE_IN
	_bl_Koeff_ = MAX
	G.Blackberry_WHITE.visible = false
	G.Blackberry_BLACK.visible = true
	G.Blackberry_BLACK.modulate.a = MAX

func _process(_delta: float) -> void:
	if Input.is_action_just_released("pause_switch"):
		if Pause_bttn.visible:
			var game_paused:bool = Pause_bttn.game_paused
			Pause_bttn.switch_pause(!game_paused)
	
	if blackberry_state == BL.OFF:
		pass # continue with referee state machine~
	else:
		# IS FADING~
		match blackberry_state:
			BL.FADE_IN:
				_bl_Koeff_ += _bl_speed # -> to MAX
			BL.FADE_OUT:
				_bl_Koeff_ -= _bl_speed # -> to MIN
		
		_bl_Koeff_ = clampf(_bl_Koeff_, MIN, MAX)
		G.Blackberry_BLACK.visible = true
		#G.Blackberry_BLACK.z_index = 4096
		#G.Blackberry_BLACK.z_as_relative = false
		G.Blackberry_BLACK.modulate.a = lerpf(MIN, MAX, _bl_Koeff_ * _bl_Koeff_)
		#prints("inn: # IS FADING~")
		
		# end FADING~
		match blackberry_state:
			BL.FADE_IN:
				if _bl_Koeff_ == MAX:
					# depend on what blackberry hides~
					Operate_with_HUD()
					
					blackberry_state = BL.FADE_OUT
			BL.FADE_OUT:
				if _bl_Koeff_ == MIN:
					# depend on what blackberry hides~
					
					blackberry_state = BL.OFF
		
		return # continiue~

func Switch_MATCH_MODE(param_enabled:bool, param_random_fighters:bool = false, param_MIDDLE_BOXER:bool = false) -> void:
	# if MATCH_MODE is enabled: param_enabled = true~
	#	we start match~ show all~
	# else:
	#	if: param_MIDDLE_BOXER = true~
	#		show left boxer~ hide right boxer~
	#	else:
	#		hide all~
	if param_enabled: # true
		#Boxer_LEFT.SLOW_MOTION.process_mode = Node.PROCESS_MODE_ALWAYS
		MATCH_MODE.process_mode = Node.PROCESS_MODE_ALWAYS
		MATCH_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
		
		Boxer_LEFT.visible = true
		Boxer_LEFT.process_mode = Node.PROCESS_MODE_ALWAYS
		#Boxer_LEFT.FLAGS.process_mode = Node.PROCESS_MODE_ALWAYS
		Boxer_LEFT.move_to_the_corner = false
		
		Boxer_RIGHT.visible = true
		Boxer_RIGHT.process_mode = Node.PROCESS_MODE_ALWAYS
		#Boxer_RIGHT.FLAGS.process_mode = Node.PROCESS_MODE_ALWAYS
		Boxer_RIGHT.move_to_the_corner = false
		
	else:
		if param_MIDDLE_BOXER:
			MATCH_MODE.process_mode = Node.PROCESS_MODE_ALWAYS
			MATCH_MODE.visible = true
			
			MATCH_HUD.process_mode = Node.PROCESS_MODE_DISABLED
			MATCH_HUD.visible = false
			
			Boxer_LEFT.visible = true
			Boxer_LEFT.process_mode = Node.PROCESS_MODE_ALWAYS
			Boxer_LEFT.boxer_state = Rigid_Boxer_class.S.MAIN
			Boxer_LEFT.move_to_the_corner = false
			Boxer_LEFT.position.x = CX.position.x
			Boxer_LEFT.visible = true
			Boxer_LEFT.FLAGS.exibition_mode = true
			#Boxer_LEFT.FLAGS.process_mode = Node.PROCESS_MODE_ALWAYS
			#Boxer_LEFT.SLOW_MOTION.process_mode = Node.PROCESS_MODE_ALWAYS
			
			G.GAME_MANAGER.MATCH_PROCESS.Go_Home_bttn.visible = false
			G.GAME_MANAGER.MATCH_PROCESS.Go_Next_bttn.visible = false
			
			Boxer_RIGHT.visible = false
			Boxer_RIGHT.process_mode = Node.PROCESS_MODE_DISABLED
			#Boxer_RIGHT.FLAGS.process_mode = Node.PROCESS_MODE_DISABLED
			
			return
		else:
			MATCH_MODE.process_mode = Node.PROCESS_MODE_DISABLED
			MATCH_HUD.process_mode = Node.PROCESS_MODE_DISABLED
			
			#Boxer_LEFT.SLOW_MOTION.process_mode = Node.PROCESS_MODE_DISABLED
			
			Boxer_LEFT.visible = false
			Boxer_LEFT.process_mode = Node.PROCESS_MODE_DISABLED
			#Boxer_LEFT.FLAGS.process_mode = Node.PROCESS_MODE_DISABLED
			
			Boxer_RIGHT.visible = false
			Boxer_RIGHT.process_mode = Node.PROCESS_MODE_DISABLED
			#Boxer_RIGHT.FLAGS.process_mode = Node.PROCESS_MODE_DISABLED
	
	MATCH_MODE.visible = param_enabled
	MATCH_HUD.visible = param_enabled
	
	if param_enabled:
		#Switch_GYM_MODE(false)
		#Disable_ALL()
		
		MATCH_PROCESS.Enabled()
		
		Boxer_LEFT.FLAGS.exibition_mode = false
		Boxer_RIGHT.FLAGS.exibition_mode = false
		
		# stand in initial positions~
		Boxer_LEFT.position.x = Boxer_LEFT.PHYSICS.Bound_Left
		Boxer_RIGHT.position.x = Boxer_LEFT.PHYSICS.Bound_Right
		
		# begin match~
		if param_random_fighters:
			MATCH_PROCESS.match_type = MATCH_PROCESS_class.type.ONE_FIGHT_MATCH
			
			var MAX_fighters:int = G.BOXERS_DATA.size() - 1
			var random_player_fighter:int = randi_range(0, MAX_fighters)
			var random_opponent_fighter:int = random_player_fighter
			# do while~
			while random_opponent_fighter == random_player_fighter:
				random_opponent_fighter = randi_range(0, MAX_fighters)
			
			var Boxer_Left_DATA:Boxer_DATA_class = G.BOXERS_DATA[random_player_fighter]
			var Boxer_Right_DATA:Boxer_DATA_class = G.BOXERS_DATA[random_opponent_fighter]
			
			# init boxers~
			Boxer_LEFT.Boxer_name = Boxer_Left_DATA._name
			Boxer_LEFT.Init_Boxer()
			Boxer_RIGHT.Boxer_name = Boxer_Right_DATA._name
			Boxer_RIGHT.Init_Boxer()
			
			# here we have both random players~
			MATCH_PROCESS.Begin_Match(random_player_fighter, random_opponent_fighter)
		else:
			MATCH_PROCESS.match_type = MATCH_PROCESS_class.type.CAREER_MATCH
			
			# here we have 1 boxer~ from CAREER / oppo: from ~ RATING choice~
			var career_player_fighter:int = G.PLAYER_DATA.CAREER.boxer_index
			var career_opponent_fighter:int = G.PLAYER_DATA.CAREER.opponent_index
			
			var Boxer_Left_DATA:Boxer_DATA_class = G.BOXERS_DATA[career_player_fighter]
			var Boxer_Right_DATA:Boxer_DATA_class = G.BOXERS_DATA[career_opponent_fighter]
			
			# init boxers~
			Boxer_LEFT.Boxer_name = Boxer_Left_DATA._name
			Boxer_LEFT.Init_Boxer()
			Boxer_RIGHT.Boxer_name = Boxer_Right_DATA._name
			Boxer_RIGHT.Init_Boxer()
			
			MATCH_PROCESS.Begin_Match(career_player_fighter, career_opponent_fighter)
	else:
		MATCH_PROCESS.Disabled()

func Switch_GYM_MODE(param_enabled:bool, param_ring_visible:bool = false) -> void:
	if param_enabled: # show GYM_MODE~ true
		Gym_walls.visible = param_enabled # true
		Crowd.visible = !param_enabled # false
		
		Ring.visible = param_ring_visible
	else: # show MATCH_MODE~ false
		Gym_walls.visible = param_enabled
		Crowd.visible = !param_enabled
		
		Ring.visible = true

func Disable_ALL() -> void:
	for HUD_link:Base_HUD_class in HUD_STACK_ARR:
		HUD_link._Enable_HUD(false)
		HUD_link.visible = false
		HUD_link.process_mode = Node.PROCESS_MODE_DISABLED

func HUD_Switch(param_HUD:int, param_one_fight:bool = false) -> void:
	#if blackberry_state == BL.OFF:
	new_HUD = param_HUD
	blackberry_state = BL.FADE_IN
	_bl_Koeff_ = MIN
	
	if new_HUD == MATCH_ROOM:
		one_fight_flag = param_one_fight
	else:
		one_fight_flag = false

func Operate_with_HUD() -> void:
	# case: MATCH_ROOM~
	if new_HUD == MATCH_ROOM:
		Switch_GYM_MODE(false, true)
		Switch_MATCH_MODE(true, one_fight_flag)
		
		HUD_enabled(false, current_HUD)
		if current_HUD == MATCH_ROOM:
			if G.GAME_MANAGER.MATCH_PROCESS.match_type == MATCH_PROCESS_class.type.CAREER_MATCH:
				# ~ show NPC_HUD - only~ in CAREER mode~
				G.NPC_HUD.visible = true
				G.NPC_HUD.Hide_ALL()
				G.NPC_HUD.Disabled()
	else:
		# not in MATCH_ROOM~
		var show_ring:bool = false
		match new_HUD:
			CHOOSE_FIGHTER:
				show_ring = true
			DRESS_ROOM:
				show_ring = true
		
		Switch_GYM_MODE(true, show_ring) # ok~ show ring~
		
		var hide_case:bool = false # hide MATCH HUD~
		match current_HUD:
			MATCH_ROOM:
				hide_case = true
			CHOOSE_FIGHTER:
				hide_case = true
			DRESS_ROOM:
				hide_case = true
		
		if show_ring:
			Switch_MATCH_MODE(false, false, true)
		
		if hide_case:
			Switch_MATCH_MODE(false)
		
		if current_HUD != MATCH_ROOM:
			HUD_enabled(false, current_HUD)
		
		HUD_enabled(true, new_HUD)
	
	current_HUD = new_HUD

func HUD_enabled(param_flag:bool, param_HUD_index:int) -> void:
	if param_HUD_index < 0:
		return # BREAKPOINT~
	
	var HUD_link:Base_HUD_class = HUD_STACK_ARR[param_HUD_index - 1]
	if param_flag:
		HUD_link._Enable_HUD(true)
		HUD_link.visible = true
		HUD_link.process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		HUD_link._Enable_HUD(false)
		HUD_link.visible = false
		HUD_link.process_mode = Node.PROCESS_MODE_DISABLED

func get_Boxer_DATA_by_name(param_Boxer_name:String) -> Boxer_DATA_class:
	for Boxer_DATA_Obj:Boxer_DATA_class in G.BOXERS_DATA:
		if Boxer_DATA_Obj._name == param_Boxer_name:
			return Boxer_DATA_Obj
	
	return G.BOXERS_DATA[0] # extra~
