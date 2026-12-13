## Global class - container - communication HUB~
class_name G
extends Node

static var Debug_flag:bool = true
## N - скрыть/показать ВСЮ отладочную отрисовку (скелет, кружки-маркеры, сенсоры)
static var DEBUG_DRAW:bool = true

static var nl:String = "\n"

static var MIN:float = 0.0
static var MAX:float = 1.0

static var TEX:Texture_set_class
static var BTTN_TEX:Bttn_Texture_set_class

static var Shadow_SRC = preload("res://ASSETS/GRAPHICS/BOXER/BASE_BOXER/Boxer_Shadow.png")
static var Championship_String_SRC = preload("res://SCENES/HUD/INTERFACE/championship_string.tscn")

static var STUN_Logo_SRC = preload("res://SCENES/GAMEPLAY/stun_pop_up.tscn")

static var Kappa_SRC = preload("res://SCENES/GAMEPLAY/kappa.tscn")

static var Debug_HUD:Debug_HUD_class
static var SLOW_MOTION:SLOW_MOTION_class
static var KAPPA:Kappa_class

# global link~
static var PLAYER_DATA:PLAYER_DATA_class
static var GAME_MANAGER:GAME_MANAGER_class
static var BOXER_CONSTRUCT:Boxer_Construct_class
static var PARTICLES_SERVER:PARTICLES_SERVER_class

## Sound Manager~
static var SOUND_ENGINE:SOUND_ENGINE_class

static var Blackberry_WHITE:ColorRect
static var Blackberry_BLACK:ColorRect

static var NPC_HUD:NPC_HUD_class

# === TUNER~ лаборатория ощущений боя ===
static var TUNER:DEBUG_TUNER_class
static var MOTION:MOTION_RECORDER_class
static var TUNER_OPEN:bool = false
# кривые фаз удара~ (индексы enum Drag_Marker_EX_class: NONE/KOEFF/EXP/SMOOTH/OUT)
# замах - плавно, выброс - резко, возврат - мягко в конце
static var TUNER_CURVES:Dictionary = {
	"swing_curve": 6,   # KOEFF
	"release_curve": 5, # NONE
	"back_curve": 8,    # SMOOTH
}



# Конвертер RGB (0-255) → HEX
static func rgb_to_hex(r: int, g: int, b: int, alpha: float = 1.0) -> String:
	var color = Color(r / 255.0, g / 255.0, b / 255.0, alpha)
	return color.to_html(alpha < 1.0)

# Конвертер HEX → RGB (0-255)
static func hex_to_rgb(hex: String) -> Dictionary:
	var color = Color(hex)
	return {
		"r": int(color.r * 255),
		"g": int(color.g * 255),
		"b": int(color.b * 255),
		"a": color.a
	}

# area layers indexes~
static var hit_layer_L_Head:int = 7
static var hit_layer_R_Head:int = 8
static var hit_layer_L_Body:int = 9
static var hit_layer_R_Body:int = 10
static var hit_layer_L_Block:int = 11
static var hit_layer_R_Block:int = 12
static var hit_layer_L_Fist:int = 13
static var hit_layer_R_Fist:int = 14

enum ARM { NONE, LEFT, RIGHT }

# В G.gd

static var BOXERS_DATA:Array[Boxer_DATA_class]
static var RATING_SYSTEM:Rating_System_class

static func SHOW_MONEY(param_Money: int) -> String:
	var str_val: String = str(param_Money)
	var result: String = ""
	var counter: int = 0
	
	for i in range(str_val.length() - 1, -1, -1):
		result = str_val[i] + result
		counter += 1
		if counter % 3 == 0 and i > 0:
			result = "," + result
	
	return "$ " + result
	
