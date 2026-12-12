## NPC - Window - used in places - where Manager is / Tariner is~
class_name NPC_HUD_class
extends Control

enum { MANAGER, TRAINER_A, TRAINER_B }

@export var TEX_Manager:CompressedTexture2D
@export var TEX_Tariner_A:CompressedTexture2D
@export var TEX_Tariner_B:CompressedTexture2D

@export var SPEECH_GENERATOR:SPEECH_GENERATOR_class

@export var Marker_Trainer_cx:Control
@export var Marker_Trainer_L:Control

var MIN:float = 0.0
var MAX:float = 1.0

var active_NPC_index:int = 0: # set image~
	set(value):
		active_NPC_index = value
		match active_NPC_index:
			MANAGER:
				Trainer_image.texture = G.TEX.Manager
			TRAINER_A:
				Trainer_image.texture = G.TEX.Trainer_A
			TRAINER_B:
				Trainer_image.texture = G.TEX.Trainer_B
		#Baloon.visible = false
	get:
		return active_NPC_index

@export var Trainer_image:TextureRect

@export var Baloon:Control
@export var Current_speech:String = ""

@export var Debug_Info:Label

@export var STR_ARR:Array[Label]
var STR_count:int

# BS - baloon states~
enum BS{ FADE_IN, FADE_OUT, SHOW, OFF }
var BS_keys:Array
var baloon_state:int = BS.OFF
var _Koeff_baloon:float = MIN
var _Koeff_baloon_speed:float = 0.05
var Baloon_base_pos:Vector2
var Baloon_low_pos:Vector2

# TS - trainer states~
enum TS{ APPEAR_BOTTOM, DISAPPEAR_TO_BOTTOM, WAIT, SPEAK, FADE_IN, OFF }
var TS_keys:Array
var trainer_state:int = TS.OFF
var _Koeff_Trainer:float = MIN
var _Koeff_Trainer_speed:float = 0.05
var Trainer_base_pos:Vector2
var Trainer_low_pos:Vector2

signal NPC_Ready
signal NPC_Hidden

func init_NPC(param_index:int, param_hidden:bool = false) -> void: # NPC_HUD_class.MANAGER / TRAINER_A
	# assign NPC index~
	active_NPC_index = param_index
	
func _ready() -> void:
	
	STR_count = STR_ARR.size()
	
	BS_keys = BS.keys()
	TS_keys = TS.keys()
	
	Baloon_base_pos = Vector2(158.0, 67.0) #Baloon.position
	Baloon_low_pos = Baloon_base_pos
	Baloon_low_pos.y += 275.0
	
	Trainer_base_pos = Vector2(0.0, 54.0) #Trainer_image.position
	Trainer_low_pos = Trainer_base_pos
	Trainer_low_pos.y += 290.0
	
	prints("test: Baloon_base_pos = ", Baloon_base_pos, " / Baloon_low_pos = ", Baloon_low_pos)
	prints("test: Trainer_base_pos = ", Trainer_base_pos, " / Trainer_low_pos = ", Trainer_low_pos)
	
	init_NPC(MANAGER) # first init~ all next times - we use PLAYER_DATA.Trainer_index
	#Hide_ALL()

func Hide_Baloon() -> void:
	_Koeff_baloon = MIN
	Baloon.modulate = Color.WHITE
	Baloon.modulate.a = MIN
	Baloon.position = Baloon_low_pos
	Clear_STR_Stack()

func Hide_Trainer() -> void:
	_Koeff_Trainer = MIN
	Trainer_image.modulate = Color.WHITE
	Trainer_image.modulate.a = MIN
	Trainer_image.position = Trainer_low_pos

func Hide_Trainer_to_Bottom() -> void:
	trainer_state = TS.DISAPPEAR_TO_BOTTOM
	#_Koeff_Trainer = MAX
	#Trainer_image.position = Trainer_base_pos
	baloon_state = BS.FADE_OUT

func Permanent_Show_Trainer() -> void:
	trainer_state = TS.FADE_IN
	baloon_state = BS.OFF
	Hide_Trainer()
	Hide_Baloon()
	Trainer_image.position = Trainer_base_pos

func Show_Trainer() -> void:
	trainer_state = TS.APPEAR_BOTTOM

func Hide_ALL() -> void:
	trainer_state = TS.OFF
	baloon_state = BS.OFF
	Hide_Trainer()
	Hide_Baloon()

func Disabled() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED

func Enabled() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("test"):
		Hide_ALL()
	if Input.is_action_just_pressed("W_action"):
		Show_Trainer()
	if Input.is_action_just_pressed("S_action"):
		Hide_Trainer_to_Bottom()
	if Input.is_action_just_pressed("A_action"):
		Permanent_Show_Trainer()
	
	Debug_Info.text = "baloon_state = " + BS_keys[baloon_state] + " / trainer_state = " + TS_keys[trainer_state]
	Debug_Info.text += G.nl + "_Koeff_Trainer = " + str(_Koeff_Trainer) + " / _Koeff_baloon = " + str(_Koeff_baloon)
	Debug_Info.text += G.nl + "Trainer_image.pos = " + str(Trainer_image.position) + " / Baloon.pos = " + str(Baloon.position)
	
	#if trainer_state == TS.DISAPPEAR_TO_BOTTOM:
		#prints("DISAPPEAR: _Koeff_Trainer = ", _Koeff_Trainer, " trainer_state = ", TS_keys[trainer_state])
	
	if baloon_state < BS.OFF:
		match baloon_state:
			BS.FADE_IN:
				_Koeff_baloon += _Koeff_baloon_speed
				_Koeff_baloon = clampf(_Koeff_baloon, MIN, MAX)
				
				Baloon.modulate = lerp(Color.BLACK, Color.WHITE, _Koeff_baloon)
				Baloon.modulate.a = lerpf(MIN, MAX, _Koeff_baloon)
				#Baloon.position.y = lerpf(Baloon_base_pos.y, Baloon_low_pos.y, MAX - _Koeff_baloon * _Koeff_baloon)
				Baloon.position.y = Baloon_base_pos.y + (Baloon_low_pos.y - Baloon_base_pos.y) * (MAX - _Koeff_baloon)
				
				if _Koeff_baloon == MAX: # interpolation is done~
					
					baloon_state = BS.SHOW
			
			BS.FADE_OUT:
				_Koeff_baloon -= _Koeff_baloon_speed
				_Koeff_baloon = clampf(_Koeff_baloon, MIN, MAX)
				
				Baloon.modulate = lerp(Color.BLACK, Color.WHITE, _Koeff_baloon)
				Baloon.modulate.a = lerpf(MIN, MAX, _Koeff_baloon)
				#Baloon.position.y = lerpf(Baloon_base_pos.y, Baloon_low_pos.y, MAX - _Koeff_baloon * _Koeff_baloon)
				Baloon.position.y = Baloon_base_pos.y + (Baloon_low_pos.y - Baloon_base_pos.y) * (MAX - _Koeff_baloon)
				
				if _Koeff_baloon == MIN: # interpolation is done~
					
					baloon_state = BS.OFF
			
			BS.SHOW:
				# show speech~
				Show_Baloon_speech()
				
				NPC_Ready.emit()
				#prints("# show speech~ BS.SHOW: / Show_Baloon_speech() / NPC_Ready.emit() ")
				
				baloon_state = BS.OFF
	
	if trainer_state < TS.OFF:
		match trainer_state:
			TS.APPEAR_BOTTOM:
				_Koeff_Trainer += _Koeff_Trainer_speed
				_Koeff_Trainer = clampf(_Koeff_Trainer, MIN, MAX)
				
				Trainer_image.modulate = lerp(Color.BLACK, Color.WHITE, _Koeff_Trainer)
				Trainer_image.modulate.a = lerpf(MIN, MAX, _Koeff_Trainer)
				#Trainer_image.position.y = lerpf(Trainer_base_pos.y, Trainer_low_pos.y, MAX - _Koeff_Trainer * _Koeff_Trainer)
				Trainer_image.position.y = Trainer_base_pos.y + (Trainer_low_pos.y - Trainer_base_pos.y) * (MAX - _Koeff_Trainer)
				
				if _Koeff_Trainer == MAX: # interpolation is done~
					
					trainer_state = TS.SPEAK
			
			TS.DISAPPEAR_TO_BOTTOM:
				_Koeff_Trainer -= _Koeff_Trainer_speed
				_Koeff_Trainer = clampf(_Koeff_Trainer, MIN, MAX)
				
				Trainer_image.modulate = lerp(Color.BLACK, Color.WHITE, _Koeff_Trainer)
				Trainer_image.modulate.a = lerpf(MIN, MAX, _Koeff_Trainer)
				#Trainer_image.position.y = lerpf(Trainer_base_pos.y, Trainer_low_pos.y, MAX - _Koeff_Trainer * _Koeff_Trainer)
				Trainer_image.position.y = Trainer_base_pos.y + (Trainer_low_pos.y - Trainer_base_pos.y) * (MAX - _Koeff_Trainer)
				
				#prints("TS.DISAPPEAR_TO_BOTTOM: ", _Koeff_Trainer)
				
				if _Koeff_Trainer == MIN: # interpolation is done~
					
					NPC_Hidden.emit()
					
					trainer_state = TS.OFF
			
			TS.FADE_IN: # Permanent show~
				_Koeff_Trainer += _Koeff_Trainer_speed
				_Koeff_Trainer = clampf(_Koeff_Trainer, MIN, MAX)
				
				Trainer_image.modulate = lerp(Color.BLACK, Color.WHITE, _Koeff_Trainer)
				Trainer_image.modulate.a = lerpf(MIN, MAX, _Koeff_Trainer)
				
				if _Koeff_Trainer == MAX: # interpolation is done~
					
					trainer_state = TS.SPEAK
			
			TS.SPEAK:
				# show speech~
				
				Hide_Baloon()
				baloon_state = BS.FADE_IN
				
				trainer_state = TS.OFF
			
			TS.WAIT:
				# НИЧЕГО НЕ ДЕЛАЕМ, ПРОСТО ЖДЁМ
				pass

func Clear_STR_Stack() -> void:
	for STR_Label:Label in STR_ARR:
		STR_Label.text = ""

func Charge_Speech() -> void:
	SPEECH_GENERATOR.Generate()
	prints("Charge_Speech() : ", Current_speech)
	Show_Baloon_speech()

## Показать произвольную реплику в балуне NPC~
## (используется, когда текст готовит не SPEECH_GENERATOR, а сам HUD - например RATING_ROOM)
## строки разделяются символом '*' (он же G.nl в G.SHOW-строках), максимум STR_ARR.size() строк
func Show_Speech(param_text:String) -> void:
	if param_text == "":
		return
	Current_speech = param_text
	Show_Baloon_speech()
	# балун выезжает снизу и проявляется~
	_Koeff_baloon = MIN
	baloon_state = BS.FADE_IN

func Show_Baloon_speech() -> void:
	# строки балуна разделяются '*'; переводы строки тоже считаем разделителем~
	var operate_String:String = Current_speech.replace("\n", "*")
	var lines:PackedStringArray = operate_String.split("*", false) # без пустых строк~
	
	for index:int in STR_count:
		var STR_Label:Label = STR_ARR[index]
		if index < lines.size():
			STR_Label.text = lines[index]
		else:
			STR_Label.text = ""
