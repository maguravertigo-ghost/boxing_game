## Stores global Player data~
class_name PLAYER_DATA_class
extends Node

enum { NOVICE, PROFESSIONAL }

# self stats~
var MONEY:int = 1000000
var Career_points:int = 999 # 40 # 0

enum TR{ NOT_SET_YET, TRAINER_A, TRAINER_B }
var Trainer_index:int = TR.NOT_SET_YET # not_set_yet

var MATCHES_TOTAL_COUNTER:int = 0
var WINS_in_NOVICE:int = 1 # 1 # debug
var WINS_in_PRO:int = 1 # debug

var HALL_of_FAME_ARR:Array[Career_Statictics_class] = []

# Ended Career - Statictics
class Career_Statictics_class extends Object:
	var Boxer_Name:String = "not_set_yet"
	var AGE:int = 0
	
	var MATCHES_TOTAL:int = 0
	
	var WIN_STREAK:int = 0
	
	var WINS:int = 0
	var DRAWS:int = 0
	var LOSES:int = 0
	var KOs:int = 0


# Career Object~
var CAREER:Active_Career_class
class Active_Career_class extends Object:
	var Boxer_Data_link:Boxer_DATA_class
	
	var boxer_index:int = -1
	var opponent_index:int = -1
	
	# tatto : body parts~
	var tatto_body:CompressedTexture2D
	var tatto_R_shoulder:CompressedTexture2D
	var tatto_R_forearm:CompressedTexture2D
	var tatto_L_shoulder:CompressedTexture2D
	var tatto_L_forearm:CompressedTexture2D
	var tatto_R_leg:CompressedTexture2D
	var tatto_L_leg:CompressedTexture2D
	# gloves~
	var custom_R_glove:CompressedTexture2D
	var custom_L_glove:CompressedTexture2D
	# pants~
	var custom_pants:CompressedTexture2D
	# shoes~
	var custom_R_shoe:CompressedTexture2D
	var custom_L_shoe:CompressedTexture2D
	
	# upgrades
	var upgrade_age:int = 0
	var _status:String = "Prospect"
	   
	var upgrade_health:int = 0
	var upgrade_strength:int = 0
	var upgrade_chin:int = 0
	var upgrade_recovery:int = 0
	
	var MATCHES_TOTAL:int = 0
	
	var WIN_STREAK:int = 0
	
	var WINS:int = 0
	var DRAWS:int = 0
	var LOSES:int = 0
	var KOs:int = 0
	
	# Last matchses data~
	var LAST_MATCHES_ARR:Array[Match_Data_class] = []
	
	# Championship roster~
	var RANKINGS_ARR:Array = []
	
	func clear_LAST_MATCHES_ARR() -> void:
		if LAST_MATCHES_ARR.size() > 0:
			for Match_DATA_obj:Match_Data_class in LAST_MATCHES_ARR:
				Match_DATA_obj.free()

# to Fill : CAREER.LAST_MATCHES_ARR
class Match_Data_class extends Object:
	var opponent_name:String = "Match_Data_oppo_name"
	var WIN:bool = false
	var DRAW:bool = false
	var LOOSE:bool = false
	
	var by_KO:bool = false
	var by_points:bool = false
	
	var in_round:int = -1

# achievement
@export var Achievment_GRID:VBoxContainer
var ACHIVEMENTS_ARR:Array = []

var active_achievment_Color:Color = Color("66cc00")
var disabled_achievment_Color:Color = Color("ff0000")
var active_Font_Color:Color = Color("d8d5f6")
var disabled_Font_Color:Color = Color("696969")

class Achivement_class extends Object:
	var name_value:String = "empty_str"
	var done:bool = false
	
	func _init(param_name:String, param_done:bool = false) -> void:
		name_value = param_name
		done = param_done
		var chance:int = randi_range(0,1)
		if chance == 0:
			done = false# param_done
		else:
			done = true

func _ready() -> void:
	G.PLAYER_DATA = self
	
	# build achivements~
	ACHIVEMENTS_ARR.clear()
	create_achivement("Win 5 matches")
	create_achivement("Win 10 matches")
	create_achivement("Became world champion in novice mode")
	create_achivement("Win novice mode without any loses")
	create_achivement("Became world champion in professional mode")
	create_achivement("Win professional mode without any loses")
	create_achivement("Win professional mode with Hesus Sanches")
	create_achivement("Fight 40 time during carrer")
	create_achivement("Win novice mode 5 times")
	create_achivement("Win professional mode 5 times")
	create_achivement("Win novice mode 10 times")
	create_achivement("Win professional mode 10 times")
	create_achivement("Became novice champion in 40 years")
	create_achivement("Became professional champion in 40 years")
	create_achivement("Get all fighters available")
	
	# Create debug Career at:
	## G.GAME_MANAGER

func get_age() -> int:
	return CAREER.upgrade_age + CAREER.Boxer_Data_link._age

func get_health() -> int:
	return CAREER.upgrade_health + CAREER.Boxer_Data_link.health

func get_strength() -> int:
	return CAREER.upgrade_strength + CAREER.Boxer_Data_link.strength

func get_chin() -> int:
	return CAREER.upgrade_chin + CAREER.Boxer_Data_link.chin

func get_recovery() -> int:
	return CAREER.upgrade_recovery + CAREER.Boxer_Data_link.recovery

func Start_Career(param_debug:bool = true, param_index:int = -1) -> void:
	if CAREER != null:
		CAREER.free() # debug~
	
	CAREER = Active_Career_class.new()
	CAREER.boxer_index = param_index
	if param_debug:
		# debug career~
		var total_boxers:int = G.BOXERS_DATA.size()
		var random_index:int = randi_range(0, total_boxers - 1)
		CAREER.Boxer_Data_link = G.BOXERS_DATA[random_index]
	else:
		CAREER.Boxer_Data_link = G.BOXERS_DATA[param_index]
	
	# RANKIGNS~
	var total_boxers:int = G.BOXERS_DATA.size() - 1
	var indexes_ARR:Array = []
	var self_index:int = -1
	var Boxer_DATA_Obj:Boxer_DATA_class
	
	for index:int in total_boxers:
		indexes_ARR.push_back(index)
		Boxer_DATA_Obj = G.BOXERS_DATA[index]
		if Boxer_DATA_Obj != null:
			if Boxer_DATA_Obj._name == CAREER.Boxer_Data_link._name:
				self_index = index
	
	indexes_ARR.shuffle()
	# find self~ by self_index~
	indexes_ARR.remove_at(self_index)
	# add at last~
	indexes_ARR.push_back(self_index)
	
	# build Rankings roster~
	
	# Генерируем рейтинг
	G.RATING_SYSTEM.generate_rating()
	
	# Сохраняем массив индексов
	CAREER.RANKINGS_ARR.clear()
	CAREER.RANKINGS_ARR.append_array(G.RATING_SYSTEM.rating_indexes)

func End_Career() -> void:
	# CAREER - must exist~
	var CAREER_Statictics:Career_Statictics_class = Career_Statictics_class.new()
	CAREER_Statictics.Boxer_Name = CAREER.Boxer_Data_link._name
	CAREER_Statictics.AGE = CAREER.Boxer_Data_link._age
	
	CAREER_Statictics.MATCHES_TOTAL = CAREER.MATCHES_TOTAL
	
	CAREER_Statictics.WINS = CAREER.WINS
	CAREER_Statictics.LOSES = CAREER.LOSES
	CAREER_Statictics.DRAWS = CAREER.DRAWS
	CAREER_Statictics.KOs = CAREER.KOs
	
	Push_Career_Statictics(CAREER_Statictics)
	
	CAREER.clear_LAST_MATCHES_ARR()
	CAREER.free()
	CAREER = null
	#Start_Career()

func Check_Active_Career() -> bool:
	if CAREER == null:
		return false
	else:
		return true

func Push_Career_Statictics(param_Career_Statictics:Career_Statictics_class) -> void:
	HALL_of_FAME_ARR.push_back(param_Career_Statictics)

func create_achivement(param_name:String) -> void:
	var new_achivement:Achivement_class = Achivement_class.new(param_name)
	ACHIVEMENTS_ARR.push_back(new_achivement)

#func Clear_Last_Matches_Data() -> void:
	#if LAST_MATCHES_ARR.is_empty():
		#return
	#
	#for Match_Data_obj:Match_Data_class in LAST_MATCHES_ARR:
		#if Match_Data_obj:
			#Match_Data_obj.free()
	#
	#LAST_MATCHES_ARR.clear()

func update_Achievment_GRID() -> void:
	var index_val:int = -1
	var Achivement_link:Achivement_class
	for Roster_String_obj:Roster_String_class in Achievment_GRID.get_children():
		index_val += 1
		Achivement_link = ACHIVEMENTS_ARR[index_val]
		Roster_String_obj.String_Label.text = Achivement_link.name_value
		if Achivement_link.done:
			# active_achievment_Color
			Roster_String_obj.Sensor_Body.self_modulate = active_achievment_Color
			Roster_String_obj.String_Label.add_theme_color_override("font_color", active_Font_Color)
		else:
			# disabled_achievment_Color
			Roster_String_obj.Sensor_Body.self_modulate = disabled_achievment_Color
			Roster_String_obj.String_Label.add_theme_color_override("font_color", disabled_Font_Color)

func Check_Conditions(Boxer_in_focus:Boxer_DATA_class) -> int:
	var condition_A_passed:bool = false
	var condition_B_passed:bool = false
	
	var carrer_points_cost:int = Boxer_in_focus.points_cost
	if carrer_points_cost <= Career_points:
		condition_A_passed = true
	
	if Boxer_in_focus.win_novice:
		if WINS_in_NOVICE > 0:
			condition_B_passed = true
	else:
		if Boxer_in_focus.win_pro:
			if WINS_in_PRO > 0:
				condition_B_passed = true
	
	var DIGIT_val:int = 0
	if condition_A_passed and condition_B_passed:
		DIGIT_val = 12
	else:
		if condition_B_passed:
			DIGIT_val = 20
		if condition_A_passed:
			DIGIT_val = 1
	
	return DIGIT_val
