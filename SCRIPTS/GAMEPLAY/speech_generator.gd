## Generating speech for NPC_HUD~
class_name SPEECH_GENERATOR_class
extends Node

@export var NPC_link:NPC_HUD_class

func Generate() -> void:
	# depend on current HUD~
	var current_HUD:int = G.GAME_MANAGER.current_HUD
	var new_HUD:int = G.GAME_MANAGER.new_HUD
	if new_HUD == GAME_MANAGER_class.MANAGER_ROOM:
		current_HUD = GAME_MANAGER_class.MANAGER_ROOM
	prints("Generate(): G.GAME_MANAGER.current_HUD = ",G.GAME_MANAGER.HS_keys[current_HUD])
	prints("Generate(): G.GAME_MANAGER.new_HUD = ",G.GAME_MANAGER.HS_keys[new_HUD])
	match current_HUD:
		GAME_MANAGER_class.CHOOSE_TRAINER:
			match G.PLAYER_DATA.Trainer_index:
				# constant speech~
				PLAYER_DATA_class.TR.TRAINER_A:
					NPC_link.Current_speech  = "Hire me and you will*start with $2000 in the*bank."
				PLAYER_DATA_class.TR.TRAINER_B:
					NPC_link.Current_speech  = "Hire me and you will start*with $0, but if you win your*first 5 fights I'll give you a*$5000 bonus."
		GAME_MANAGER_class.MANAGER_ROOM:
			NPC_link.Current_speech  = Manager_generate_speech()
		GAME_MANAGER_class.RATING_ROOM:
			NPC_link.Current_speech  = Trainer_generate_speech(GAME_MANAGER_class.RATING_ROOM)
		GAME_MANAGER_class.TRAINING_ROOM:
			NPC_link.Current_speech  = Trainer_generate_speech(GAME_MANAGER_class.TRAINING_ROOM)
		GAME_MANAGER_class.MATCH_ROOM:
			NPC_link.Current_speech  = Trainer_generate_speech(GAME_MANAGER_class.MATCH_ROOM)
	
	prints(":: Generate() -> ", NPC_link.Current_speech)

func Reposition_NPC_HUD(left_corner: bool) -> void:
	var Container_link: Control
	if left_corner:
		Container_link = NPC_link.Marker_Trainer_L
		NPC_link.Marker_Trainer_L.visible = true
	else:
		Container_link = NPC_link.Marker_Trainer_cx
		NPC_link.Marker_Trainer_cx.visible = true
	
	Container_link.visible = true
	
	NPC_link.get_parent().remove_child(NPC_link)
	Container_link.add_child(NPC_link)
	
	#NPC_link.anchor_left = 0.0
	#NPC_link.anchor_top = 0.0
	#NPC_link.anchor_right = 0.0
	#NPC_link.anchor_bottom = 0.0
	NPC_link.offset_left = 0
	NPC_link.offset_top = 0 - NPC_link.size.y
	NPC_link.offset_right = 0
	NPC_link.offset_bottom = 0
	
	#NPC_link.position = Vector2(0, 0 - NPC_link.size.y)
	NPC_link.pivot_offset.y = NPC_link.size.y

func Manager_generate_speech() -> String:
	# Manager is checking: if there is no last match information~ show start career speech~
	# if - there is last match information~ show speech - depending on last match results~
	var matches_count:int = G.PLAYER_DATA.CAREER.MATCHES_TOTAL
	var result_speech:String
	if matches_count == 0:
		result_speech = "People raised eyebrows*when I signed you kid, but*I see potential in you. Let's*prove the doubters wrong."
	else:
		result_speech = "test speech*for Manager"
	
	return result_speech

func Trainer_generate_speech(param_HUD_index:int) -> String:
	# Trainer generate speeches- depending on : G.GAME_MANAGER.current_HUD
	# RATING_ROOM: - at start room - show hint- about tactics / on oppo select - speech about opponent = money~ prize~
	# TRAINING_ROOM: - show : on win: hint about - what stat is useful to upgrade~ / on loose: (at carrer after championship) - shows : cut stats info -1 -2 ... etc
	# MATCH_ROOM: if : fast match mode - don't show trainer / at career mode - show trainer - with hints - on rounds process - depending on 10-9/10-8/10-7 and total score
	
	var matches_count:int = G.PLAYER_DATA.CAREER.MATCHES_TOTAL
	var result_speech:String
	
	var has_champion_title:bool = false
	
	var last_match_win:bool = false
	var last_match_draw:bool = false
	
	match param_HUD_index:
		GAME_MANAGER_class.RATING_ROOM:#Trainer_generate_speech(GAME_MANAGER_class.RATING_ROOM)
			result_speech = "test speech*for Trainer*in RATING_ROOM"
			
			var opponent_is_selected:bool = false
			var opponent_name:String = "~OPPONENT~"
			if opponent_is_selected:
				opponent_name = "Tich Wighton"
			
			if matches_count == 0:
				# start career - trainer speak:
				result_speech = "Let's start this career with*a win kid. " + opponent_name + "*shouldn't cause you too*many problems."
			else:
				# show opponent prize info~
				var extra_win:String = " + 10,000"
				var extra_loose:String = " + 10,000"
				var extra_draw:String = " + 10,000"
				result_speech = "Fight " + opponent_name + " ?*Purse for the fight is,* Win  = $4000" + extra_win + "* Loss = $2000" + extra_loose + "* Draw = $3000" + extra_draw
			
			NPC_link.Current_speech = result_speech
		
		GAME_MANAGER_class.TRAINING_ROOM:
			result_speech = "test speech*for Trainer*in TRAINING_ROOM"
			
			NPC_link.Current_speech = result_speech
		
		GAME_MANAGER_class.MATCH_ROOM:
			result_speech = "test speech*for Trainer*in MATCH_ROOM"
			
			NPC_link.Current_speech = result_speech
			
			var total_score_difference:int = 0 # 1 / 2 / 3 / 4 // 
			var round_score_difference:int = 0 # 10-9 = 1 / 10-8 = 2 / 10-7 = 3 // 9-10 = -1 / 8-10 = -2 / 7-10 = -3
			
			match round_score_difference:
				# has more round points~
				1: # 10-9
					result_speech = "Good round Champ,*stick to the game plan*and keep focused."
				2: # 10-8
					result_speech = "You are taking too many*punches kid, don't rush in.*Lets try to get back into*the fight this round."
				3: # 10-7
					result_speech = "You are taking too many*punches kid, don't rush in.*Lets try to get back into*the fight this round."
				-1: # 9-10
					result_speech = "You are taking too many*punches kid, don't rush in.*Lets try to get back into*the fight this round."
				-2: # 8-10
					result_speech = "You are taking too many*punches kid, don't rush in.*Lets try to get back into*the fight this round."
				-3: # 7-10
					result_speech = "You are taking too many*punches kid, don't rush in.*Lets try to get back into*the fight this round."
	
	return result_speech
