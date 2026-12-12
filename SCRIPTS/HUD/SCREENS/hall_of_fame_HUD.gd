## HUD to see Game Results~
class_name Hall_of_Fame_HUD_class
extends Base_HUD_class

@export var Grid_link:VBoxContainer

@export var Go_Home_bttn:Simple_Button_class

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		# need to have method to update roster~
		Update_Roster()
		
		connect_signal(Go_Home_bttn, Go_Home)
	else:
		Reinit_Buttons()
		
		disconnect_signal(Go_Home_bttn, Go_Home)

func Update_Roster() -> void:
	# Grid_link
	var Rows:int = Grid_link.get_child_count()
	
	# HALL_of_FAME_ARR
	
	var total_records:int = G.PLAYER_DATA.HALL_of_FAME_ARR.size()
	var record_index:int = 0
	var size_difference:int = total_records - Rows
	if size_difference > 0:
		record_index = size_difference
	
	for current_Row:int in Rows:
		var Row_string:Matches_String_class = Grid_link.get_child(current_Row) # link to~
		
		var display_string:String = build_display_string(record_index, total_records)
		
		Row_string.String_Label.text = display_string
		
		record_index += 1

func build_display_string(param_record_index:int, param_total_records:int) -> String:
	# check if index out of bounds~
	if param_record_index >= param_total_records:
		return "" # empty string
	
	var Hall_Record_Obj:PLAYER_DATA_class.Career_Statictics_class = G.PLAYER_DATA.HALL_of_FAME_ARR[param_record_index]
	var display_string:String = Hall_Record_Obj.Boxer_Name + " : "
	display_string += "age: " + str(Hall_Record_Obj.AGE + randi_range(0,20))
	display_string += " / matches: " + str(Hall_Record_Obj.MATCHES_TOTAL + randi_range(20,40))
	display_string += " / W: " + str(Hall_Record_Obj.WINS + randi_range(0,99))
	display_string += " / L: " + str(Hall_Record_Obj.LOSES + randi_range(0,99))
	display_string += " / D: " + str(Hall_Record_Obj.DRAWS + randi_range(0,99))
	display_string += " / KO: " + str(Hall_Record_Obj.KOs + randi_range(0,99))
	display_string += " / win streak: " + str(Hall_Record_Obj.WIN_STREAK + randi_range(0,99))
	
	return display_string

func Go_Home() -> void:
	prints("Hall_of_Fame_HUD_class :action: Go_Home()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MAIN_MENU)
