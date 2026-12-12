## HUD to ???
class_name Manager_Room_HUD_class
extends Base_HUD_class

@export var Rankings_bttn:Simple_Button_class

@export var NPC_HUD:NPC_HUD_class

@export var Money_value:Label

var left_corner:bool = true


func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		#~ reposition~
		G.NPC_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
		G.NPC_HUD.visible = true
		# make NPC at position~
		G.NPC_HUD.SPEECH_GENERATOR.Reposition_NPC_HUD(left_corner)
		
		NPC_HUD.init_NPC(NPC_HUD_class.MANAGER)
		
		G.NPC_HUD.Permanent_Show_Trainer()
		
		G.NPC_HUD.Charge_Speech()
		
		Money_value.text = G.SHOW_MONEY(G.PLAYER_DATA.MONEY)
		
		connect_signal(Rankings_bttn, Rating_Room)
	else:
		Reinit_Buttons()
		
		disconnect_signal(Rankings_bttn, Rating_Room)

func Rating_Room() -> void:
	prints("Manager_Room_HUD_class :action: Rating_Room()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.RATING_ROOM)
