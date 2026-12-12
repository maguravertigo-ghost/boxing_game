## HUD to manage fight in rankings~ rating~ to go get champion~
class_name Rating_Room_HUD_class
extends Base_HUD_class

# labels~
# self~
@export var Self_Bio_Screen:TextureRect
@export var Self_BIO_block:Control
@export var Self_Name:Label
@export var Self_Data:Label
# oppo~
@export var Oppo_Bio_Icon:TextureRect
@export var Oppo_Card_Window:Panel
@export var Oppo_Name:Label
@export var Boxer_Description:Label

@export var Points_value:Label # career points~

@export var Roster_container:VBoxContainer # RANKINGS~

@export var Choice_Group:Control # YES/NO~

@export var NPC_HUD:NPC_HUD_class # NPC~

@export var Yes_bttn:Simple_Button_class
@export var No_bttn:Simple_Button_class

@export var Training_bttn:Simple_Button_class
@export var Go_Home_bttn:Simple_Button_class

var Oppo_index:int = -1

var left_corner:bool = true

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		# need to have method to update roster~
		Oppo_Card_Window.visible = false
		Self_BIO_block.visible = true
		
		Choice_Group.visible = false
		
		Update_self_DATA()
		
		# NPC~
		#~ reposition~
		G.NPC_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
		G.NPC_HUD.visible = true
		# make NPC at position~
		G.NPC_HUD.SPEECH_GENERATOR.Reposition_NPC_HUD(left_corner)
		
		NPC_HUD.init_NPC(G.PLAYER_DATA.Trainer_index)
		
		G.NPC_HUD.Permanent_Show_Trainer()
		
		G.NPC_HUD.Charge_Speech()
		
		connect_signal(Yes_bttn, Yes_start_match)
		connect_signal(No_bttn, No_cancel_match)
		connect_signal(Training_bttn, Training_HUD)
		connect_signal(Go_Home_bttn, Go_Home)
	else:
		G.NPC_HUD.Hide_ALL()
		
		Reinit_Buttons()
		
		disconnect_signal(Yes_bttn, Yes_start_match)
		disconnect_signal(No_bttn, No_cancel_match)
		disconnect_signal(Training_bttn, Training_HUD)
		disconnect_signal(Go_Home_bttn, Go_Home)

func Update_self_DATA() -> void:
	Points_value.text = str(G.PLAYER_DATA.Career_points)
	var Boxer_DATA_link:Boxer_DATA_class = G.PLAYER_DATA.CAREER.Boxer_Data_link
	
	Self_Bio_Screen.texture = Boxer_DATA_link.Bio_Screen
	Self_Name.text = Boxer_DATA_link._name
	
	var data_text_string:String = "Wins: " + str(G.PLAYER_DATA.CAREER.WINS)
	data_text_string += G.nl + "Loses: " + str(G.PLAYER_DATA.CAREER.LOSES)
	data_text_string += G.nl + "Draws: " + str(G.PLAYER_DATA.CAREER.DRAWS)
	data_text_string += G.nl + "KOs: " + str(G.PLAYER_DATA.CAREER.KOs)
	data_text_string += G.nl + "age: " + str(G.PLAYER_DATA.get_age())
	data_text_string += G.nl + "Money: " + G.SHOW_MONEY(G.PLAYER_DATA.MONEY)
	
	Self_Data.text = data_text_string
	
	# remove existed : Championship_String_class~
	for Championship_String:Championship_String_class in Roster_container.get_children():
		Championship_String.queue_free()
	
	# G.PLAYER_DATA.CAREER / CAREER.RANKINGS_ARR.
	# Roster_container
	var Boxer_DATA_Obj:Boxer_DATA_class
	var new_buttons_count:int = G.PLAYER_DATA.CAREER.RANKINGS_ARR.size()
	var rank_index:int
	for repeat:int in new_buttons_count:
		var new_Championship_String:Championship_String_class = G.Championship_String_SRC.instantiate() as Championship_String_class
		
		# init~
		rank_index = G.PLAYER_DATA.CAREER.RANKINGS_ARR[repeat]
		Boxer_DATA_Obj = G.BOXERS_DATA[rank_index]
		var Caption_string:String = "# " + str(repeat + 1) + " . " + Boxer_DATA_Obj._name
		var CH_String_type:int
		# types{ UNAVALABLE, SELF, OPPONENT }
		if Boxer_DATA_Obj._name == G.PLAYER_DATA.CAREER.Boxer_Data_link._name:
			CH_String_type = Championship_String_class.types.SELF
		else:
			CH_String_type = Championship_String_class.types.UNAVALABLE
		new_Championship_String.set_Caption(Caption_string, CH_String_type)
		
		Roster_container.add_child(new_Championship_String)
		new_Championship_String.base_bttn_release.connect(Show_Oppo.bind(rank_index))

func Show_Oppo(param_index:int) -> void:
	prints("Rating_Room_HUD_class :action: Show_Oppo(param_index)")
	var Boxer_DATA_Obj:Boxer_DATA_class = G.BOXERS_DATA[param_index]
	if Boxer_DATA_Obj._name == G.PLAYER_DATA.CAREER.Boxer_Data_link._name:
		# self clicked~
		Oppo_Card_Window.visible = false
		Self_BIO_block.visible = true
		
		Choice_Group.visible = false
		
		Oppo_index = -1
	else:
		# oppo clicked~
		Oppo_Card_Window.visible = true
		Self_BIO_block.visible = false
		
		Choice_Group.visible = true
		
		Oppo_index = param_index
		
		# Update Oppo info~
		Oppo_Bio_Icon.texture = Boxer_DATA_Obj.Bio_Icon
		Oppo_Name.text = Boxer_DATA_Obj._name
		Boxer_Description.text = Boxer_DATA_Obj.self_description
		
		# NPC Speech~
		var show_mssg:String = "Fight " + Boxer_DATA_Obj._name + " ?"
		show_mssg += G.nl + "Purse for the fight is,"
		show_mssg += G.nl + " Win  = $4000"
		show_mssg += G.nl + " Loss = $2000"
		show_mssg += G.nl + " Draw = $3000"
		
		NPC_HUD.Show_Speech(show_mssg)
	
func No_cancel_match() -> void:
	prints("Rating_Room_HUD_class :action: No_cancel_match()")
	# self clicked~
	Oppo_Card_Window.visible = false
	Self_BIO_block.visible = true
	
	Choice_Group.visible = false

func Yes_start_match() -> void:
	prints("Rating_Room_HUD_class :action: Yes_start_match()")
	#G.BOXER_CONSTRUCT.create_boxer(G.PLAYER_DATA.CAREER.Boxer_Data_link, G.GAME_MANAGER.Boxer_LEFT)
	#var Boxer_DATA_obj:Boxer_DATA_class = G.BOXERS_DATA[Oppo_index]
	#G.BOXER_CONSTRUCT.create_boxer(G.GAME_MANAGER.get_Boxer_DATA_by_name(Boxer_DATA_obj._name), G.GAME_MANAGER.Boxer_RIGHT)
	#
	#G.GAME_MANAGER.Boxer_LEFT.FLAGS.exibition_mode = false
	#G.GAME_MANAGER.Boxer_RIGHT.FLAGS.exibition_mode = false
	#
	#G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MATCH_ROOM)
	G.PLAYER_DATA.CAREER.opponent_index = Oppo_index
	#G.GAME_MANAGER.Switch_MATCH_MODE(true)
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MATCH_ROOM, false)

func Training_HUD() -> void:
	prints("Rating_Room_HUD_class ::: Training_HUD()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.TRAINING_ROOM)

func Go_Home() -> void:
	prints("Rating_Room_HUD_class :action: Go_Home()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MAIN_MENU)
