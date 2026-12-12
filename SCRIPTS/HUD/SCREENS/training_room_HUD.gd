## HUD to Change player's (fighter) stats - buy for money
class_name Training_Room_HUD_class
extends Base_HUD_class

var MIN:float = 0.0
var MAX:float = 1.0
var MAX_Points:int = 10
var MAX_str:String = "~ MAX ~"

enum { HEALTH, POWER, CHIN, RECOVERY }

# stats bttns~ add~
@export var Add_bttn_Health:Simple_Button_class
@export var Add_bttn_Power:Simple_Button_class
@export var Add_bttn_Chin:Simple_Button_class
@export var Add_bttn_Recovery:Simple_Button_class
# labels~ upgrade cost~
@export var Cost_Health_Label:Label
@export var Cost_Power_Label:Label
@export var Cost_Chin_Label:Label
@export var Cost_Recovery_Label:Label
# SB~ set~
@export var SB_Health:Stat_block_class
@export var SB_Power:Stat_block_class
@export var SB_Chin:Stat_block_class
@export var SB_Recovery:Stat_block_class

@export var Boxer_name:Label
@export var Boxer_Status:Label
@export var Boxer_Money:Label

@export var Grid:VBoxContainer

@export var Dressing_bttn:Simple_Button_class
@export var Rankings_bttn:Simple_Button_class

var left_corner:bool = true

@export var NPC_HUD:NPC_HUD_class # NPC~

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		#~ reposition~
		G.NPC_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
		G.NPC_HUD.visible = true
		# make NPC at position~
		G.NPC_HUD.SPEECH_GENERATOR.Reposition_NPC_HUD(left_corner)
		
		G.NPC_HUD.init_NPC(G.PLAYER_DATA.Trainer_index)
		
		G.NPC_HUD.Permanent_Show_Trainer()
		
		G.NPC_HUD.Charge_Speech()
		
		# need to have method to update roster~
		Update_self_DATA()
		
		connect_signal(Add_bttn_Health, Upgrade_STAT.bind(HEALTH))
		connect_signal(Add_bttn_Power, Upgrade_STAT.bind(POWER))
		connect_signal(Add_bttn_Chin, Upgrade_STAT.bind(CHIN))
		connect_signal(Add_bttn_Recovery, Upgrade_STAT.bind(RECOVERY))
		
		connect_signal(Dressing_bttn, Dressing_Room)
		connect_signal(Rankings_bttn, Rankings_Room)
	else:
		G.NPC_HUD.Hide_ALL()
		
		Reinit_Buttons()
		
		disconnect_signal(Add_bttn_Health, Upgrade_STAT)
		disconnect_signal(Add_bttn_Power, Upgrade_STAT)
		disconnect_signal(Add_bttn_Chin, Upgrade_STAT)
		disconnect_signal(Add_bttn_Recovery, Upgrade_STAT)
		
		disconnect_signal(Dressing_bttn, Dressing_Room)
		disconnect_signal(Rankings_bttn, Rankings_Room)

func Update_self_DATA() -> void:
	# name / status / money
	Boxer_name.text = G.PLAYER_DATA.CAREER.Boxer_Data_link._name
	Boxer_Status.text = "Status: " + G.PLAYER_DATA.CAREER._status
	Boxer_Money.text = "Money: " + G.SHOW_MONEY(G.PLAYER_DATA.MONEY)
	
	var HP_val:int = G.PLAYER_DATA.get_health()
	SB_Health.rebuild_UNITS("Health", HP_val)
	var STR_val:int = G.PLAYER_DATA.get_strength()
	SB_Power.rebuild_UNITS("Power", STR_val)
	var CHN_val:int = G.PLAYER_DATA.get_chin()
	SB_Chin.rebuild_UNITS("Chin", CHN_val)
	var REC_val:int = G.PLAYER_DATA.get_recovery()
	SB_Recovery.rebuild_UNITS("Recovery", REC_val)
	
	# calculate cost~
	Operate_With_STAT(HP_val, Cost_Health_Label, Add_bttn_Health)
	Operate_With_STAT(STR_val, Cost_Power_Label, Add_bttn_Power)
	Operate_With_STAT(CHN_val, Cost_Chin_Label, Add_bttn_Chin)
	Operate_With_STAT(REC_val, Cost_Recovery_Label, Add_bttn_Recovery)
	
	## update Last matches~ NEED FUNCTION HERE~

func Operate_With_STAT(param_Points:int, param_label:Label, param_Button:Simple_Button_class) -> void:
	if param_Points == MAX_Points: # HP~
		param_label.text = MAX_str
		param_Button.modulate.a = MIN
		param_Button.disable_self()
	else:
		var Upgrade_cost:int = Calculate_Cost(param_Points)
		param_label.text = G.SHOW_MONEY(Upgrade_cost)
		
		if Upgrade_cost > G.PLAYER_DATA.MONEY:
			param_Button.modulate.a = MIN
			param_Button.disable_self()
		else:
			param_Button.modulate.a = MAX
			param_Button.enable_self()

func Calculate_Cost(param_Points:int) -> int:
	var cost:int = 4000
	match param_Points:
		5:
			cost = 5000
		6:
			cost = 6000
		7:
			cost = 7000
		8:
			cost = 9000
		9:
			cost = 11000
	
	return cost

func Upgrade_STAT(param_STAT:int) -> void:
	prints("Training_Room_HUD_class :action: Upgrade_STAT(",param_STAT,")")
	var Label_lnk:Label
	var Button_lnk:Simple_Button_class
	var cost:int
	var new_points:int
	
	match param_STAT:
		HEALTH:
			Label_lnk = Cost_Health_Label
			Button_lnk = Add_bttn_Health
			G.PLAYER_DATA.CAREER.upgrade_health += 1
			new_points = G.PLAYER_DATA.get_health()
			SB_Health.rebuild_UNITS("Health", new_points)
		POWER:
			Label_lnk = Cost_Power_Label
			Button_lnk = Add_bttn_Power
			G.PLAYER_DATA.CAREER.upgrade_strength += 1
			new_points = G.PLAYER_DATA.get_strength()
			SB_Power.rebuild_UNITS("Power", new_points)
		CHIN:
			Label_lnk = Cost_Chin_Label
			Button_lnk = Add_bttn_Chin
			G.PLAYER_DATA.CAREER.upgrade_chin += 1
			new_points = G.PLAYER_DATA.get_chin()
			SB_Chin.rebuild_UNITS("Chin", new_points)
		RECOVERY:
			Label_lnk = Cost_Recovery_Label
			Button_lnk = Add_bttn_Recovery
			G.PLAYER_DATA.CAREER.upgrade_recovery += 1
			new_points = G.PLAYER_DATA.get_recovery()
			SB_Recovery.rebuild_UNITS("Recovery", new_points)
	
	Operate_With_STAT(new_points, Label_lnk, Button_lnk)
	
	# Update Money~
	cost = Calculate_Cost(new_points - 1)
	G.PLAYER_DATA.MONEY -= cost
	Boxer_Money.text = "Money: " + G.SHOW_MONEY(G.PLAYER_DATA.MONEY)

func Dressing_Room() -> void:
	prints("Training_Room_HUD_class ::: Dressing_Room()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.DRESS_ROOM)

func Rankings_Room() -> void:
	prints("Training_Room_HUD_class ::: Rankings_Room()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.RATING_ROOM)

func Go_Home() -> void:
	prints("Training_Room_HUD_class :action: Go_Home()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MAIN_MENU)
