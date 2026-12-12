## Manage match Score table~
class_name Score_Manager_class
extends Control

# punches price - to define round winner~ scores 10-9 / 10-8 / 10-7
var cross_cost:int = 1
var jab_cost:int = 2
var uppercut_cost:int = 3
var stun_cost:int = 5
var knockdown_cost:int = 10

# left boxer~
@export var R1_L:Label
@export var R2_L:Label
@export var R3_L:Label
@export var R4_L:Label
@export var Total_L:Label
# right boxer~
@export var R1_R:Label
@export var R2_R:Label
@export var R3_R:Label
@export var R4_R:Label
@export var Total_R:Label

# sets~
var Left_Data_ARR:Array[Label] = []
var Right_Data_ARR:Array[Label] = []

func _ready() -> void:
	# for left boxer~
	Left_Data_ARR.push_back(R1_L)
	Left_Data_ARR.push_back(R2_L)
	Left_Data_ARR.push_back(R3_L)
	Left_Data_ARR.push_back(R4_L)
	Left_Data_ARR.push_back(Total_L)
	
	# for right boxer~
	Right_Data_ARR.push_back(R1_R)
	Right_Data_ARR.push_back(R2_R)
	Right_Data_ARR.push_back(R3_R)
	Right_Data_ARR.push_back(R4_R)
	Right_Data_ARR.push_back(Total_R)
	
	# clear~
	Clear_Table()

func clear_Column(param_Data_ARR:Array) -> void:
	for Column_Label:Label in param_Data_ARR:
		Column_Label.text = ""

func Clear_Table() -> void:
	clear_Column(Left_Data_ARR)
	clear_Column(Right_Data_ARR)

func Build_Table(Scores_LEFT:MATCH_PROCESS_class.Scores_class, Scores_RIGHT:MATCH_PROCESS_class.Scores_class, param_round_number:int) -> void:
	# Scores_LEFT / Scores_RIGHT
	var scores_left:int = 0
	var scores_right:int = 0
	var score_val:int = 0
	
	var skip_warning:bool = true
	#if Scores_LEFT.Rounds_points_ARR.size() == 0:
		#skip_warning = false
		#prints("WARNING: Scores_LEFT.Rounds_points_ARR.size() == 0")
	#if Scores_RIGHT.Rounds_points_ARR.size() == 0:
		#skip_warning = false
		#prints("WARNING: Scores_RIGHT.Rounds_points_ARR.size() == 0")
	
	if skip_warning:
		# сколько раундов реально есть в таблице~ (защита от пустого массива - KO в 1-м раунде)
		var rounds_by_data:int = mini(Scores_LEFT.Rounds_points_ARR.size(), Scores_RIGHT.Rounds_points_ARR.size())
		var rounds_by_labels:int = mini(Left_Data_ARR.size(), Right_Data_ARR.size()) - 1 # минус Total
		var rounds_to_show:int = mini(mini(param_round_number, rounds_by_data), rounds_by_labels)
		rounds_to_show = maxi(rounds_to_show, 0)
		
		for round_index:int in rounds_to_show:
			var left_Label:Label = Left_Data_ARR[round_index]
			score_val = Scores_LEFT.Rounds_points_ARR[round_index]
			scores_left += score_val
			left_Label.text = str(score_val)
			
			var right_Label:Label = Right_Data_ARR[round_index]
			score_val = Scores_RIGHT.Rounds_points_ARR[round_index]
			scores_right += score_val
			right_Label.text = str(score_val)
	
	# total~
	if Total_L: Total_L.text = str(scores_left)
	if Total_R: Total_R.text = str(scores_right)

func Calculate_Round_Scores(Scores_LEFT:MATCH_PROCESS_class.Scores_class, Scores_RIGHT:MATCH_PROCESS_class.Scores_class) -> void:
	# Scores_LEFT / Scores_RIGHT
	var summ_counter:int = 0
	
	# cross - 1 point / jab - 2 points / uppercut - 3 points
	summ_counter += Scores_LEFT.cross_landed_counter * cross_cost
	summ_counter += Scores_LEFT.jab_landed_counter * jab_cost
	summ_counter += Scores_LEFT.uppercut_landed_counter * uppercut_cost
	summ_counter += Scores_LEFT.stuns_counter * stun_cost
	summ_counter += Scores_LEFT.knockdowns_counter * knockdown_cost
	
	var points_by_punches_for_L:int = summ_counter
	
	summ_counter = 0
	# cross - 1 point / jab - 2 points / uppercut - 3 points
	summ_counter += Scores_RIGHT.cross_landed_counter * cross_cost
	summ_counter += Scores_RIGHT.jab_landed_counter * jab_cost
	summ_counter += Scores_RIGHT.uppercut_landed_counter * uppercut_cost
	summ_counter += Scores_RIGHT.stuns_counter * stun_cost
	summ_counter += Scores_RIGHT.knockdowns_counter * knockdown_cost
	
	var points_by_punches_for_R:int = summ_counter
	
	var add_Score_for_L:int = 0
	var add_Score_for_R:int = 0
	
	var score_difference:int = absi(points_by_punches_for_R - points_by_punches_for_L)
	# fix if both - are equal~
	if score_difference == 0:
		var chance:int = randi_range(0,1)
		if chance == 0:
			points_by_punches_for_L += 1
		else:
			points_by_punches_for_R += 1
	
	# debug~
	if points_by_punches_for_L > points_by_punches_for_R:
		add_Score_for_L = 10
		if score_difference > 20:
			add_Score_for_R = 7
		else:
			if score_difference > 10:
				add_Score_for_R = 8
			else:
				add_Score_for_R = 9
	else:
		add_Score_for_R = 10
		if score_difference > 20:
			add_Score_for_L = 7
		else:
			if score_difference > 10:
				add_Score_for_L = 8
			else:
				add_Score_for_L = 9
	
	Scores_LEFT.Rounds_points_ARR.push_back(add_Score_for_L)
	Scores_RIGHT.Rounds_points_ARR.push_back(add_Score_for_R)
