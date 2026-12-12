## HUD to start Career
class_name Career_HUD_class
extends Base_HUD_class

# Career_block~
@export var New_Career_bttn:Simple_Button_class
@export var Continue_Career_bttn:Simple_Button_class
# Sub_Menu_Career~
@export var Sub_Menu_Career:VBoxContainer
@export var Novice_bttn:Simple_Button_class
@export var Pro_bttn:Simple_Button_class

# Retire_Boxer_block~
@export var Retire_Boxer_block:Control
@export var End_Career_bttn:Simple_Button_class
# Choice_block~
@export var Choice_block:TextureRect
@export var Yes_bttn:Simple_Button_class
@export var No_bttn:Simple_Button_class

# Hall of Fame~
@export var Hall_of_Fame_bttn:Simple_Button_class

@export var Go_Home_bttn:Simple_Button_class


func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		G.PLAYER_DATA.update_Achievment_GRID()
		
		# define active career~
		var Active_Career_detected:bool = G.PLAYER_DATA.Check_Active_Career()
		
		Sub_Menu_Career.visible = false # hide block - to Start~ career~
		Choice_block.visible = false # hide block - to end~ career~
		
		# Career_block~
		if Active_Career_detected: # - - CONTINUE - - career~ can retire
			Retire_Boxer_block.visible = true # show block to retire boxer~
			
			# Hide~Show
			Hide_Button(New_Career_bttn)
			Show_Button(Continue_Career_bttn)
			Show_Button(End_Career_bttn)
			
			# Show~
			Show_Button(Yes_bttn)
			Show_Button(No_bttn)
			
			# signals~
			connect_signal(Continue_Career_bttn, Continue_Career) # continue~
			
			# Choice block~
			connect_signal(End_Career_bttn, Show_Choice_HUD) # retire~
			
		else:
			# NEW CAREER - can't retire/ can start only~
			Retire_Boxer_block.visible = true # hide block to retire boxer~
			
			# Hide~
			Hide_Button(Continue_Career_bttn)
			Hide_Button(End_Career_bttn)
			
			# Show~
			Show_Button(New_Career_bttn)
			
			# signals~
			connect_signal(New_Career_bttn, Start_New_Career) # continue~
		
		# Hall and go-home~
		connect_signal(Hall_of_Fame_bttn, Show_Hall_of_Fame)
		connect_signal(Go_Home_bttn, Go_Home)
	else:
		Reinit_Buttons()
		
		disconnect_signal(New_Career_bttn, Start_New_Career)
		# New_Career_bttn
		disconnect_signal(Novice_bttn, Start_Novice_Career)
		disconnect_signal(Pro_bttn, Start_Pro_Career)
		
		disconnect_signal(Continue_Career_bttn, Continue_Career)
		
		disconnect_signal(End_Career_bttn, Show_Choice_HUD)
		# End_Career_bttn
		disconnect_signal(Yes_bttn, Yes_pressed)
		disconnect_signal(No_bttn, No_pressed)
		
		disconnect_signal(Hall_of_Fame_bttn, Show_Hall_of_Fame)
		disconnect_signal(Go_Home_bttn, Go_Home)

func Show_Choice_HUD() -> void:
	if Choice_block.visible: # Choice_HUD_is_active
		# show~ End_Career_bttn - hide Choice_block - reverse
		Show_Button(End_Career_bttn)
		
		Choice_block.visible = false
		
		disconnect_signal(Yes_bttn, Yes_pressed)
		disconnect_signal(No_bttn, No_pressed)
	else:
		# hide~ End_Career_bttn - show Choice_block - forvard
		Hide_Button(End_Career_bttn)
		
		Choice_block.visible = true
		
		connect_signal(Yes_bttn, Yes_pressed) # Yes~
		connect_signal(No_bttn, No_pressed) # No~
	

func Start_New_Career() -> void:
	prints("Career_HUD_class ::: Start_New_Career()")
	Hide_Button(New_Career_bttn)
	Sub_Menu_Career.visible = true
	connect_signal(Novice_bttn, Start_Novice_Career) # continue~
	connect_signal(Pro_bttn, Start_Pro_Career) # continue~

func End_Current_Career() -> void:
	prints("Career_HUD_class ::: End_Current_Career() - retire boxer")
	G.PLAYER_DATA.End_Career()
	
	Show_Hall_of_Fame()

func Show_Hall_of_Fame() -> void:
	prints("Career_HUD_class ::: Show_Hall_of_Fame()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.HALL_OF_FAME)

func Start_Novice_Career() -> void:
	prints("Career_HUD_class :SUB: Start_Novice_Career()")
	Career_is_selected(G.PLAYER_DATA.NOVICE)

func Start_Pro_Career() -> void:
	prints("Career_HUD_class :SUB: Start_Pro_Career()")
	Career_is_selected(G.PLAYER_DATA.PROFESSIONAL)

func Continue_Career() -> void:
	prints("Career_HUD_class :action: Continue_Career()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.RATING_ROOM)

func Yes_pressed() -> void:
	prints("Career_HUD_class :action: Yes_pressed()")
	End_Current_Career()

func No_pressed() -> void:
	prints("Career_HUD_class :action: No_pressed()")
	#Choice_block.visible = false
	Show_Choice_HUD()

func Go_Home() -> void:
	prints("Career_HUD_class :action: Go_Home()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MAIN_MENU)
	prints("Test: # simulate toggle~ B")

func Career_is_selected(param_career_type:int) -> void:
	# here we GO: to RATING~ if career is active~
	# or to CHOOSE_FIGHTER~
	
	# define active career~
	var Active_Career_detected:bool = G.PLAYER_DATA.Check_Active_Career()
	if Active_Career_detected:
		G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.RATING_ROOM)
	else:
		G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.CHOOSE_FIGHTER)
