## HUD to ???
class_name Dress_Room_HUD_class
extends Base_HUD_class

@export var Rankings_bttn:Simple_Button_class

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		connect_signal(Rankings_bttn, Ranking_Room)
	else:
		Reinit_Buttons()
		
		disconnect_signal(Rankings_bttn, Ranking_Room)

func Ranking_Room() -> void:
	prints("Dress_Room_HUD_class ::: Ranking_Room()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.RATING_ROOM)
