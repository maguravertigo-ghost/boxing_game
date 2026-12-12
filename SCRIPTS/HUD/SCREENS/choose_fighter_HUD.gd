## HUD to Choose base career fighter
class_name Choose_Fighter_HUD_class
extends Base_HUD_class

@export var Boxer_MIDDLE:Rigid_Boxer_class
@export var Boxer_Construct:Boxer_Construct_class

@export var Stats_Block:Stats_Block_base_class

@export var Points_value:Label

@export var Boxer_name:Label
@export var Boxer_age:Label

@export var Condition_top:Label
@export var Condition_bottom:Label

@export var Prev_bttn:Simple_Button_class
@export var Next_bttn:Simple_Button_class

@export var Go_Next_bttn:Simple_Button_class
@export var Buy_bttn:Simple_Button_class

var fighter_index:int = 0
var fighter_index_MAX:int = 21

@export var unlocked_Color:Color = Color("#ffffff")
@export var passed_Color:Color = Color("#ffffff")
@export var restrict_Color:Color = Color("#ffffff")

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		fighter_index_MAX = G.BOXERS_DATA.size() - G.GAME_MANAGER.hidden_boxers_count
		
		Points_value.text = str(G.PLAYER_DATA.Career_points)
		
		Buy_bttn.visible = false
		
		fighter_index = 0
		Update_fighter()
		
		connect_signal(Prev_bttn, Prev_Fighter)
		connect_signal(Next_bttn, Next_Fighter)
		
		connect_signal(Go_Next_bttn, Go_Next)
		connect_signal(Buy_bttn, Buy_Fighter)
	else:
		Reinit_Buttons()
		
		disconnect_signal(Prev_bttn, Prev_Fighter)
		disconnect_signal(Next_bttn, Next_Fighter)
		
		disconnect_signal(Go_Next_bttn, Go_Next)
		disconnect_signal(Buy_bttn, Buy_Fighter)

func Go_Next() -> void:
	prints("Choose_Fighter_HUD_class :action: Go_Next()")
	# start new Career~
	G.PLAYER_DATA.Start_Career(false, fighter_index)
	
	G.GAME_MANAGER.Switch_MATCH_MODE(false)
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.CHOOSE_TRAINER)

func Buy_Fighter() -> void:
	prints("Choose_Fighter_HUD_class :action: Buy_Fighter() _> unlock")
	
	var Boxer_in_focus:Boxer_DATA_class = G.BOXERS_DATA[fighter_index]
	Boxer_in_focus.unlocked = true
	
	G.PLAYER_DATA.Career_points -= Boxer_in_focus.points_cost
	Points_value.text = str(G.PLAYER_DATA.Career_points)
	
	Update_fighter()

func Prev_Fighter() -> void:
	prints("Choose_Fighter_HUD_class :action: Prev_Fighter()")
	fighter_index -= 1
	if fighter_index < 0:
		fighter_index = fighter_index_MAX - 1
	Update_fighter()

func Next_Fighter() -> void:
	prints("Choose_Fighter_HUD_class :action: Next_Fighter()")
	fighter_index += 1
	if fighter_index == fighter_index_MAX:
		fighter_index = 0
	Update_fighter()

func Update_fighter() -> void:
	prints("Choose_Fighter_HUD_class :function: Update_fighter()",fighter_index)
	fighter_index = clampi(fighter_index, 0, fighter_index_MAX)
	# G.BOXERS_DATA
	var Boxer_in_focus:Boxer_DATA_class = G.BOXERS_DATA[fighter_index]
	Boxer_name.text = Boxer_in_focus._name
	Boxer_age.text = "age : " + str(Boxer_in_focus._age)
	
	var show_Buy_bttn:bool = false
	if Boxer_in_focus.unlocked: # UNLOCKED
		Condition_top.text = ""
		Condition_bottom.text = "~ UNLOCKED ~"
		
		Condition_top.add_theme_color_override("font_color", unlocked_Color)
		Condition_bottom.add_theme_color_override("font_color", unlocked_Color)
		# unlocked_Color / passed_Color / restrict_Color
	else: # LOCKED
		# conditions~
		Condition_top.text = Boxer_in_focus.condition_A # + " /" + str(Boxer_in_focus.points_cost)
		Condition_bottom.text = Boxer_in_focus.condition_B
		
		# check buy conditions~
		var conditions_check_DIGIT:int = G.PLAYER_DATA.Check_Conditions(Boxer_in_focus)
		
		# can show BUY button~
		if conditions_check_DIGIT == 0:
			Condition_top.add_theme_color_override("font_color", restrict_Color)
			Condition_bottom.add_theme_color_override("font_color", restrict_Color)
		else:
			if conditions_check_DIGIT == 1:
				# passed A - only~
				Condition_top.add_theme_color_override("font_color", passed_Color)
				Condition_bottom.add_theme_color_override("font_color", restrict_Color)
				
				if Boxer_in_focus.win_novice == false and Boxer_in_focus.win_pro == false:
					Condition_bottom.add_theme_color_override("font_color", passed_Color)
					# all passed
					show_Buy_bttn = true
			else:
				if conditions_check_DIGIT == 20:
					# passed B - only~
					Condition_top.add_theme_color_override("font_color", restrict_Color)
					Condition_bottom.add_theme_color_override("font_color", passed_Color)
				else:
					# passed both: A & B ~ 12
					Condition_top.add_theme_color_override("font_color", passed_Color)
					Condition_bottom.add_theme_color_override("font_color", passed_Color)
					
					# all passed
					show_Buy_bttn = true
	
	if show_Buy_bttn:
		Show_Button(Buy_bttn)
		Hide_Button(Go_Next_bttn)
	else:
		Hide_Button(Buy_bttn)
		Show_Button(Go_Next_bttn)
	
	Stats_Block.HEALTH_Stat_block.rebuild_UNITS("HEALTH", Boxer_in_focus.health)
	Stats_Block.POWER_Stat_block.rebuild_UNITS("STRENGTH", Boxer_in_focus.strength)
	Stats_Block.CHIN_Stat_block.rebuild_UNITS("CHIN", Boxer_in_focus.chin)
	Stats_Block.RECOVERY_Stat_block.rebuild_UNITS("RECOVERY", Boxer_in_focus.recovery)
	
	var Boxer_DATA_obj:Boxer_DATA_class = G.BOXERS_DATA[fighter_index]
	Boxer_Construct.create_boxer(G.GAME_MANAGER.get_Boxer_DATA_by_name(Boxer_DATA_obj._name), Boxer_MIDDLE)
