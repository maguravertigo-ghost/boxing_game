## Match (Fight-Night) game logic~
class_name MATCH_PROCESS_class
extends Node

# to define statistics~
enum type{ CAREER_MATCH, ONE_FIGHT_MATCH }
var match_type:int = type.CAREER_MATCH
var match_is_ended:bool = false

enum S{ MATCH_BEGIN, ROUND_START, ROUND_PROCESS, ROUND_END, ROUND_BETWEEN, MATCH_END, REFEREE_EVENT, OFF }
var state:int = S.MATCH_BEGIN
var S_keys:Array

enum R{ NONE, ONE, TWO, THREE, FOUR }
var round_counter:int = R.NONE:
	set(value):
		round_counter = value
		Round_counter_Label.text = Round_prefix + str(round_counter)
	get:
		return round_counter

var MIN_time:int = 0
var MAX_time:int = 60 # 60
var time_counter:int = 0:
	set(value):
		time_counter = value
		Time_counter_Label.text = Time_prefix + str(time_counter)
	get:
		return time_counter
var timer_delay:int = 0
var timer_delay_MAX:int = 60
var TIME_CUT:int = 0 # 1~ debug~

@export var Dist_Label:Label
@export var Boxer_LEFT:Rigid_Boxer_class
@export var Boxer_RIGHT:Rigid_Boxer_class

@export var Boxer_Construct:Boxer_Construct_class

@export var REFEREE:Referee_class
@export var Time_n_Round_Panel:Panel
@export var Scores:Score_Manager_class

@export var Time_counter_Label:Label
var Time_prefix:String = "TIME: "
@export var Round_counter_Label:Label
var Round_prefix:String = "Round: "

@export var Go_Next_bttn:Simple_Button_class
@export var Go_Home_bttn:Simple_Button_class
@export var Pause_bttn:Pause_bttn_class

@export var AREA:Control

# тренер в перерыве между раундами~
@export var NPC_HUD_link:NPC_HUD_class
@export var Marker_Trainer_L:Control
var between_rounds_speech_shown:bool = false

var dist_value:float
var dist_value_MIN:float = 200.0

# player~
var player_Boxer_index:int = -1
# opponent~
var opponent_Boxer_index:int = -1

var Scores_LEFT:Scores_class
var Scores_RIGHT:Scores_class

class Scores_class:
	# statistics~
	var hits_thrown:int = 0
	var hits_landed:int = 0
	# statistics~ KO~ round score
	var stuns_counter:int = 0
	var knockdowns_counter:int = 0
	# punches~
	var cross_landed_counter:int = 0
	var jab_landed_counter:int = 0
	var uppercut_landed_counter:int = 0
	
	var Rounds_points_ARR:Array = []
	
	func reset_all_round_counters() -> void:
		# statistics~
		hits_thrown = 0
		hits_landed = 0
		stuns_counter = 0
		knockdowns_counter = 0
		# punches~
		cross_landed_counter = 0
		jab_landed_counter = 0
		uppercut_landed_counter = 0
	
	func clear_all_data() -> void:
		reset_all_round_counters()
		
		Rounds_points_ARR.clear()

func _ready() -> void:
	S_keys = S.keys()
	
	Scores_LEFT = Scores_class.new()
	Scores_RIGHT = Scores_class.new()
	
	Go_Home_bttn.base_bttn_release.connect(Event_Perform_Go_Home)
	Go_Next_bttn.base_bttn_release.connect(Event_Perform_Go_Manager)
	
	REFEREE.show_all_exept_Referee.connect(Show_ALL_exept_Referee)
	REFEREE.hide_all_exept_Referee.connect(Hide_ALL_exept_Referee)
	REFEREE.event_get_up.connect(Event_Perform_GET_UP)
	REFEREE.event_K_O.connect(Event_Perform_K_O)
	
	G.Blackberry_WHITE.visible = false
	G.Blackberry_BLACK.visible = false
	
	Disabled()

func Show_ALL_exept_Referee() -> void:
	Show_ALL(true)
	REFEREE.visible = false
	Enabled()
	state = S.ROUND_PROCESS
	prints("EVENT: next >> Show_ALL_exept_Referee ()")

func Hide_ALL_exept_Referee() -> void:
	G.GAME_MANAGER.Boxer_LEFT.process_mode = Node.PROCESS_MODE_INHERIT
	G.GAME_MANAGER.Boxer_RIGHT.process_mode = Node.PROCESS_MODE_INHERIT
	
	Show_ALL(false)
	REFEREE.visible = true
	Disabled()
	state = S.OFF
	prints("EVENT: next >> Hide_ALL_exept_Referee ()")

func Event_Perform_GET_UP() -> void:
	# define boxer at knockout (knockdown)~ get him up on his feet~
	#var Boxer_at_Knockdown:Rigid_Boxer_class
	#
	#Boxer_at_Knockdown = G.GAME_MANAGER.MATCH_PROCESS.REFEREE.Boxer_at_Knockdown
	#
	for Boxer_link:Rigid_Boxer_class in G.GAME_MANAGER.BOXERS_STACK:
		Boxer_link.base_stance()
		Boxer_link.Stop_Corner_Movement()
	
	# operate with blackberry~
	REFEREE.blackberry_state = Referee_class.BL.FADE_IN
	REFEREE.blackberry_event = Referee_class.BL_evt.HIDE
	
	state = S.ROUND_PROCESS # continue~
	Enabled()
	prints("EVENT: next >> Event_Perform_GET_UP ()")

func Event_Perform_K_O() -> void:
	# define last man standing~
	var Last_Boxer_Standing:Rigid_Boxer_class
	if G.GAME_MANAGER.Boxer_LEFT.boxer_state == Rigid_Boxer_class.S.MAIN:
		Last_Boxer_Standing = G.GAME_MANAGER.Boxer_LEFT
	else:
		Last_Boxer_Standing = G.GAME_MANAGER.Boxer_RIGHT
	
	Last_Boxer_Standing.Move_to_the_Corner()
	
	# operate with blackberry~
	REFEREE.blackberry_state = Referee_class.BL.FADE_IN
	REFEREE.blackberry_event = Referee_class.BL_evt.HIDE
	
	#~
	Scores.Calculate_Round_Scores(Scores_LEFT, Scores_RIGHT)
	Scores.Build_Table(Scores_LEFT, Scores_RIGHT, round_counter)
	Time_n_Round_Panel.visible = false
	Scores.visible = true
	
	Event_Perform_END_MATCH() # KO - match is ended~
	Enabled()
	prints("EVENT: next >> Event_Perform_K_O ()")

func Event_Perform_Go_Home() -> void:
	Disabled()
	Pause_bttn.switch_pause(false)
	
	Event_Perform_END_MATCH()
	
	#G.GAME_MANAGER.Switch_MATCH_MODE(false, false)
	#G.GAME_MANAGER.Switch_GYM_MODE(true, false)
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MAIN_MENU)

func Event_Perform_Go_Manager() -> void:
	Disabled()
	Event_Perform_END_MATCH()
	
	#G.GAME_MANAGER.Switch_MATCH_MODE(false, false)
	#G.GAME_MANAGER.Switch_GYM_MODE(true, false)
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MANAGER_ROOM)

func Event_Perform_END_MATCH() -> void:
	prints("INN: Event_Perform_END_MATCH()")
	match_is_ended = true
	
	if match_type == type.ONE_FIGHT_MATCH:
		# hide pause button~
		Go_Next_bttn.visible = false # go to the main menu~
		Go_Home_bttn.visible = true
	else:
		Go_Next_bttn.visible = true # go to the manager room~
		Go_Home_bttn.visible = false
	
	Pause_bttn.visible = false
	
	state = S.MATCH_END

func Disabled() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED

func Enabled() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func Show_ALL(param_is_visible:bool) -> void:
	# Method to hide and disable group of elements of MATCH PROCESS~
	# - To hide:
	# 		: Area hide + disable (includes : BOXERS & FLAGS (&Debug_HUD)/PARTICLES_SERVER/SLOW_MOTION/)
	# 		: MATCH_HUD hide + disable
	# 		: Pause_HUD - controls by Pause_bttn ***
	
	
	G.GAME_MANAGER.MATCH_HUD.visible = param_is_visible
	Pause_bttn.visible = param_is_visible
	
	AREA.visible = param_is_visible
	
	# process~
	if not param_is_visible:
		G.GAME_MANAGER.MATCH_HUD.process_mode = Node.PROCESS_MODE_DISABLED
		AREA.process_mode = Node.PROCESS_MODE_DISABLED
		Pause_bttn.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		G.GAME_MANAGER.MATCH_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
		AREA.process_mode = Node.PROCESS_MODE_INHERIT
		Pause_bttn.process_mode = Node.PROCESS_MODE_ALWAYS

func Show_Referee(param_show:bool, is_counting:bool = true) -> void:
	# Start event programm~ 
	# 		FIRST: we init referee and blackberry~ hide Pause_bttn - to prevent using pause
	# 		SECOND: at referee we send signal to hide & disable all elements~
	prints("EVENT: ENTER >> Show_Referee ()")
	if param_show:
		if is_counting:
			REFEREE.Init_referee(Referee_class.type.COUNT) # count from knockdown~
		else:
			REFEREE.Init_referee(Referee_class.type.IS_DONE) # counting is useless - boxer is done (can't fight anymore)~
		
		Pause_bttn.visible = false # hide~
		
		G.Blackberry_BLACK.visible = true # prepare Blackberry
		
		state = S.REFEREE_EVENT
	else:
		Pause_bttn.visible = true # show~
		
		REFEREE.Hide()
		
		if match_is_ended:
			state = S.ROUND_PROCESS
		else:
			state = S.ROUND_PROCESS



func Add_statistics(param_Boxer:Rigid_Boxer_class) -> void:
	# here we have a link to boxer who was damaged~
	var Statistics_Object:Scores_class
	var is_player:bool = true
	var opposite_Boxer:Rigid_Boxer_class
	if param_Boxer.Boxer_side == param_Boxer.Side_RIGHT:
		is_player = false
		Statistics_Object = Scores_LEFT # Scores_LEFT - if is_player = false
		opposite_Boxer = G.GAME_MANAGER.Boxer_LEFT
	else:
		Statistics_Object = Scores_RIGHT # Scores_LEFT - if is_player = true
		opposite_Boxer = G.GAME_MANAGER.Boxer_RIGHT
	
	match opposite_Boxer.in_punch_state_now:
		Rigid_Boxer_class.S.CROSS:
			Statistics_Object.cross_landed_counter += Scores.cross_cost
		Rigid_Boxer_class.S.JAB:
			Statistics_Object.jab_landed_counter += Scores.jab_cost
		Rigid_Boxer_class.S.UPPERCUT:
			Statistics_Object.uppercut_landed_counter += Scores.uppercut_cost
	
	

func Begin_Match(param_left_Boxer_index:int, param_right_Boxer_index:int) -> void:
	player_Boxer_index = param_left_Boxer_index
	opponent_Boxer_index = param_right_Boxer_index
	
	match_is_ended = false
	
	# hide elements~
	Scores.visible = false
	Go_Home_bttn.visible = false
	Go_Home_bttn.init_bttn()
	Go_Next_bttn.visible = false
	Go_Next_bttn.init_bttn()
	
	Time_n_Round_Panel.visible = true
	
	Pause_bttn.visible = true
	Pause_bttn.init_bttn()
	Pause_bttn.switch_pause(false)
	
	# init referee~
	REFEREE.Hide()
	
	# clear data~
	Scores_LEFT.clear_all_data()
	Scores_RIGHT.clear_all_data()
	
	# begin new round count~
	round_counter = R.NONE
	
	# reset flags~
	G.GAME_MANAGER.Boxer_LEFT.move_to_the_corner = false
	G.GAME_MANAGER.Boxer_RIGHT.move_to_the_corner = false
	G.GAME_MANAGER.Boxer_LEFT.in_punch_state_now = Rigid_Boxer_class.NONE
	G.GAME_MANAGER.Boxer_RIGHT.in_punch_state_now = Rigid_Boxer_class.NONE
	
	state = S.MATCH_BEGIN

## Реплика тренера между раундами~ (левый нижний угол, REPLICA-заглушка)
func Show_Between_Rounds_Trainer() -> void:
	if NPC_HUD_link == null:
		return
	if between_rounds_speech_shown:
		return # уже показали в этом перерыве~
	between_rounds_speech_shown = true
	
	# NPC переезжает в левый нижний угол ринга~
	if G.GAME_MANAGER != null and G.GAME_MANAGER.NPC_HUD_link != null:
		Npc_Place_In_Left_Corner()
	
	NPC_HUD_link.process_mode = Node.PROCESS_MODE_ALWAYS
	NPC_HUD_link.visible = true
	NPC_HUD_link.init_NPC(G.PLAYER_DATA.Trainer_index)
	NPC_HUD_link.Permanent_Show_Trainer()
	NPC_HUD_link.Show_Speech(Trainer_Replica_Name() + G.nl + Get_Between_Rounds_Replica())

func Hide_Between_Rounds_Trainer() -> void:
	between_rounds_speech_shown = false
	if NPC_HUD_link == null:
		return
	NPC_HUD_link.Hide_ALL()

## реплика-заглушка~ (позже - генератор по счёту раунда и состоянию бойца)
func Get_Between_Rounds_Replica() -> String:
	return "Keep working son, keep up the good fight."

## имя тренера для реплики~
func Trainer_Replica_Name() -> String:
	match G.PLAYER_DATA.Trainer_index:
		PLAYER_DATA_class.TR.TRAINER_A:
			return "Trainer A:"
		PLAYER_DATA_class.TR.TRAINER_B:
			return "Trainer B:"
	return "Trainer:"

## переставить NPC_HUD под левый нижний угол ринга~
func Npc_Place_In_Left_Corner() -> void:
	if G.NPC_HUD == null or Marker_Trainer_L == null:
		return
	if G.NPC_HUD.get_parent() == Marker_Trainer_L:
		return
	G.NPC_HUD.get_parent().remove_child(G.NPC_HUD)
	Marker_Trainer_L.add_child(G.NPC_HUD)
	G.NPC_HUD.offset_left = 0
	G.NPC_HUD.offset_top = -G.NPC_HUD.size.y
	G.NPC_HUD.offset_right = 0
	G.NPC_HUD.offset_bottom = 0
	G.NPC_HUD.pivot_offset.y = G.NPC_HUD.size.y

func Continue_Match() -> void:
	Scores.visible = false
	Time_n_Round_Panel.visible = true
	
	# reset flags~
	G.GAME_MANAGER.Boxer_LEFT.move_to_the_corner = false
	G.GAME_MANAGER.Boxer_LEFT.boxer_state = Rigid_Boxer_class.S.OFF
	G.GAME_MANAGER.Boxer_RIGHT.move_to_the_corner = false
	G.GAME_MANAGER.Boxer_RIGHT.boxer_state = Rigid_Boxer_class.S.OFF
	G.GAME_MANAGER.Boxer_LEFT.in_punch_state_now = Rigid_Boxer_class.NONE
	G.GAME_MANAGER.Boxer_RIGHT.in_punch_state_now = Rigid_Boxer_class.NONE
	
	state = S.ROUND_START

## Показать/скрыть все маркеры обоих боксёров~ (клавиша N)
func _set_all_markers_visible(param_visible:bool) -> void:
	for Boxer_link:Rigid_Boxer_class in G.GAME_MANAGER.BOXERS_STACK:
		for Marker_link:Drag_Marker_EX_class in Boxer_link.Markers_ARR:
			if Marker_link == null:
				continue
			Marker_link.visible = param_visible
			Marker_link.debug_draw = param_visible
			Marker_link.queue_redraw()
		# сенсоры и решатели~
		for Sensor_link:Area_Sensor_EX_class in [Boxer_link.Sensor_HEAD, Boxer_link.Sensor_BODY, Boxer_link.Sensor_BLOCK, Boxer_link.Sensor_L_ARM, Boxer_link.Sensor_R_ARM]:
			if Sensor_link != null:
				Sensor_link.queue_redraw()

func _process(_delta: float) -> void:
	#Dist_Label.text = "dist_value: " + str(dist_value)
	Dist_Label.text = "state: " + S_keys[state]
	
	# N / F2~ - скрыть/показать ВСЮ отладочную отрисовку (скелет, кружки, сенсоры)
	# клавиша дублируется напрямую: на не-латинской раскладке action может не сработать
	if Input.is_action_just_pressed("debug_draw_switch") or Input.is_key_label_pressed(KEY_N):
		G.DEBUG_DRAW = !G.DEBUG_DRAW
		_set_all_markers_visible(G.DEBUG_DRAW)
		prints("DEBUG_DRAW = ", G.DEBUG_DRAW)
	
	if Input.is_action_just_released("debug_mode"):
		G.Debug_flag = !G.Debug_flag
		
		var access_flag:bool = false
		for Boxer_link:Rigid_Boxer_class in G.GAME_MANAGER.BOXERS_STACK:
			if Boxer_link == Boxer_LEFT:
				for Marker_link:Drag_Marker_class in Boxer_link.Limbs_ARR:
					access_flag = !false
					#if Marker_link == Boxer_link.target_L_ARM:
						#access_flag = true
					#else:
						#if Marker_link == Boxer_link.target_R_ARM:
							#access_flag = !true
							
					
					if access_flag:
						Boxer_link.HEAD_Controller.to_OFF()
						Boxer_link.boxer_state = Rigid_Boxer_class.S.OFF
						Boxer_link.body_state = Rigid_Boxer_class.HS_BODY.OFF
						Boxer_link.L_ARM_Controller.to_OFF()
						Boxer_link.R_ARM_Controller.to_OFF()
					
					if access_flag:
						Marker_link.visible = G.Debug_flag
						
						Marker_link.debug_draw = G.Debug_flag
						#Marker_link.debug_info = G.Debug_flag
	
	match state:
		S.MATCH_BEGIN:
			Boxer_Construct.create_boxer(G.BOXERS_DATA[player_Boxer_index], Boxer_LEFT)
			Boxer_Construct.create_boxer(G.BOXERS_DATA[opponent_Boxer_index], Boxer_RIGHT)
			
			state = S.ROUND_START
			
		S.ROUND_START:
			# reset~
			Scores_LEFT.reset_all_round_counters()
			Scores_RIGHT.reset_all_round_counters()
			
			var temp:int = round_counter
			round_counter = temp + 1
			
			time_counter = MAX_time
			timer_delay = 0
			
			state = S.ROUND_PROCESS
			
		S.ROUND_PROCESS:
			#if Input.is_action_just_pressed("test"):
				#Show_Referee(true)
				#return
			
			# count time~
			timer_delay += 1
			if timer_delay == timer_delay_MAX:
				timer_delay = 0
				var temp:int = time_counter
				time_counter = temp - TIME_CUT
				if time_counter == MIN_time:
					# round end~
					state = S.ROUND_END
			
			dist_value = Boxer_RIGHT.position.x - Boxer_LEFT.position.x
			
			if dist_value < dist_value_MIN:
				Boxer_LEFT.PHYSICS.solve_boxer_collision()
				Boxer_RIGHT.PHYSICS.solve_boxer_collision()
			
		S.ROUND_END:
			Scores.Calculate_Round_Scores(Scores_LEFT, Scores_RIGHT)
			Scores.Build_Table(Scores_LEFT, Scores_RIGHT, round_counter)
			Time_n_Round_Panel.visible = false
			Scores.visible = true
			
			G.GAME_MANAGER.Boxer_LEFT.Move_to_the_Corner()
			G.GAME_MANAGER.Boxer_RIGHT.Move_to_the_Corner()
			
			if round_counter == R.FOUR:
				# match is ended~
				state = S.MATCH_END
			else:
				# continue~ - тренер выходит с репликой в перерыве~
				Show_Between_Rounds_Trainer()
				state = S.ROUND_BETWEEN
			
		S.ROUND_BETWEEN:
			if Input.is_action_just_released("test"):
				
				Hide_Between_Rounds_Trainer()
				Continue_Match()
		
		S.MATCH_END:
			# ~ match is ended~
			prints("S.MATCH_END: ~")
			Event_Perform_END_MATCH()
			
			state = S.OFF
		
		S.REFEREE_EVENT:
			pass
