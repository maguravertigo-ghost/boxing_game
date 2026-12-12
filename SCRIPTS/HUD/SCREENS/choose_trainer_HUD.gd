## HUD to Choose Trainer's trainer
class_name Choose_Trainer_HUD_class
extends Base_HUD_class

@export var Prev_bttn:Simple_Button_class
@export var Next_bttn:Simple_Button_class

@export var Hire_bttn:Simple_Button_class

@export var HUD_Caption:Label

var Trainer_index:int = 0
var Trainer_index_MAX:int = 1

var at_Center:bool = false

var first_time_init:bool = false
var NPC_is_hidden:bool = false
var NPC_is_ready:bool = false
var can_perform_action:bool = false
var index_DIR:int = 0

# at HUD start - reset parameters~
# show Trainer by zero index~
# desision: use state machine`
enum S{ INIT, CATCH_READY, WAIT_FOR_ACTION, CATCH_HIDDEN, OFF }
var state:int = S.INIT

var first_show:bool = false

func _process(_delta: float) -> void:
	#var S_keys:Array = S.keys()
	#HUD_Caption.text = "state : " + S_keys[state]
	#HUD_Caption.text += "\n/ GM: " + G.GAME_MANAGER.HS_keys[G.GAME_MANAGER.current_HUD]
	
	if state == S.OFF: return
	
	match state:
		S.INIT:
			NPC_is_hidden = true
			NPC_is_ready = false
			
			Trainer_index = 0
			G.PLAYER_DATA.Trainer_index = Trainer_index + 1
			G.NPC_HUD.init_NPC(G.PLAYER_DATA.Trainer_index)
			
			can_perform_action = false
			Hire_bttn.visible = false
			
			#G.NPC_HUD.Hide_ALL()
			G.NPC_HUD.Permanent_Show_Trainer()
			
			G.NPC_HUD.Charge_Speech()
			
			state = S.CATCH_READY
		
		S.CATCH_READY:
			if NPC_is_ready:
				NPC_is_ready = false
				can_perform_action = true
				
				# show button~ NPC_HUD.Hide_Trainer_to_Bottom()
				Hire_bttn.visible = true
				
				state = S.WAIT_FOR_ACTION
				
				prints("S.CATCH_READY: - INN~")
		
		S.WAIT_FOR_ACTION:
			pass
		
		S.CATCH_HIDDEN:
			if NPC_is_hidden:
				NPC_is_hidden = false
				# swap Trainers~
				G.PLAYER_DATA.Trainer_index = Trainer_index + 1
				G.NPC_HUD.init_NPC(G.PLAYER_DATA.Trainer_index)
				G.NPC_HUD.Charge_Speech()
				
				G.NPC_HUD.Show_Trainer()
				
				state = S.CATCH_READY

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		#~ reposition~
		G.NPC_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
		G.NPC_HUD.visible = true
		# make NPC at position~
		G.NPC_HUD.SPEECH_GENERATOR.Reposition_NPC_HUD(at_Center)
		# connect signals~
		G.NPC_HUD.NPC_Ready.connect(NPC_is_Ready)
		G.NPC_HUD.NPC_Hidden.connect(NPC_is_Hidden)
		
		state = S.INIT
		
		first_show = true
		
		can_perform_action = false
		
		Hire_bttn.visible = false
		
		connect_signal(Prev_bttn, Prev_Trainer)
		connect_signal(Next_bttn, Next_Trainer)
		
		connect_signal(Hire_bttn, Hire_Trainer)
	else:
		G.NPC_HUD.Hide_ALL()
		
		Reinit_Buttons()
		
		disconnect_signal(Prev_bttn, Prev_Trainer)
		disconnect_signal(Next_bttn, Next_Trainer)
		
		disconnect_signal(Hire_bttn, Hire_Trainer)
		
		if G.NPC_HUD.NPC_Ready.is_connected(NPC_is_Ready):
			G.NPC_HUD.NPC_Ready.connect(NPC_is_Ready)
		if G.NPC_HUD.NPC_Hidden.is_connected(NPC_is_Hidden):
			G.NPC_HUD.NPC_Hidden.connect(NPC_is_Hidden)

func NPC_is_Hidden() -> void:
	NPC_is_hidden = true

func NPC_is_Ready() -> void:
	NPC_is_ready = true

func Prev_Trainer() -> void:
	prints("Choose_Trainer_HUD_class :action: Prev_Trainer()")
	if can_perform_action:
		Trainer_index -= 1
		if Trainer_index < 0:
			Trainer_index = Trainer_index_MAX
		Do_Hide_NPC()

func Next_Trainer() -> void:
	prints("Choose_Trainer_HUD_class :action: Next_Trainer()")
	if can_perform_action:
		Trainer_index += 1
		if Trainer_index > Trainer_index_MAX:
			Trainer_index = 0 
		Do_Hide_NPC()

func Do_Hide_NPC() -> void:
	if first_show:
		#prints("!!! first_show : Do_Hide_NPC() = ", G.NPC_HUD.TS_keys[G.NPC_HUD.trainer_state])
		#prints("!!! first_show : G.NPC_HUD.position == G.NPC_HUD.Trainer_base_pos : ", G.NPC_HUD.Trainer_image.position == G.NPC_HUD.Trainer_base_pos)
		#prints("!!! first_show : G.NPC_HUD.position == G.NPC_HUD.Trainer_low_pos : ", G.NPC_HUD.Trainer_image.position == G.NPC_HUD.Trainer_low_pos)
		#prints("!!! first_show : _Koeff_Trainer : ", G.NPC_HUD._Koeff_Trainer)
		first_show = false
		
		NPC_is_hidden = false
		
		#G.NPC_HUD._Koeff_Trainer = G.NPC_HUD.MAX
		#G.NPC_HUD._Koeff_baloon = G.NPC_HUD.MAX
		G.NPC_HUD.Hide_Trainer_to_Bottom()
		
		#G.NPC_HUD.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		G.NPC_HUD.Hide_Trainer_to_Bottom()
	
	#G.NPC_HUD._Koeff_Trainer = G.NPC_HUD.MAX
	#G.NPC_HUD.Trainer_image.position = G.NPC_HUD.Trainer_base_pos
	#G.NPC_HUD.Trainer_image.modulate.a = G.NPC_HUD.MAX
	
	state = S.CATCH_HIDDEN
	
	Hire_bttn.visible = false
	can_perform_action = false

func Hire_Trainer() -> void:
	prints("Choose_Trainer_HUD_class :action: Hire_Trainer()")
	G.PLAYER_DATA.Trainer_index = 1 + Trainer_index
	
	G.NPC_HUD.Hide_ALL()
	
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MANAGER_ROOM)

#func Update_Trainer() -> void:
	## ~ charge default speech~
	#var active_NPC_index:int = 1 + Trainer_index
	#G.NPC_HUD.init_NPC(active_NPC_index)
	#
	#prints("Choose_Trainer_HUD_class :function: Update_Trainer()",Trainer_index)
  
