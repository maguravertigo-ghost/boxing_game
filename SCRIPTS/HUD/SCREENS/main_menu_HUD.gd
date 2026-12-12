## HUD to start Career
class_name Main_Menu_HUD_class
extends Base_HUD_class

@export var Career_button:Simple_Button_class
@export var Fast_match_button:Simple_Button_class
@export var Settings_bttn:Simple_Button_class

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		connect_signal(Career_button, Start_Career)
		connect_signal(Fast_match_button, Start_Fast_Match)
		connect_signal(Settings_bttn, Show_Settings)
	else:
		Reinit_Buttons()
		
		disconnect_signal(Career_button, Start_Career)
		disconnect_signal(Fast_match_button, Start_Fast_Match)
		disconnect_signal(Settings_bttn, Show_Settings)

func Start_Career() -> void:
	prints("Main_Menu_HUD_class ::: Start_Career()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.CAREER_START)

func Start_Fast_Match() -> void:
	prints("Main_Menu_HUD_class ::: Start_Fast_Match()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MATCH_ROOM, true)
	#G.GAME_MANAGER.Switch_MATCH_MODE(true, true)
	#G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MATCH_ROOM)

func Show_Settings() -> void:
	prints("Main_Menu_HUD_class ::: Show_Settings()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.SETTINGS)
