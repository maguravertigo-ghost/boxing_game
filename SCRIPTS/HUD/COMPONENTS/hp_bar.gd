## visualise~ HP bar events
class_name HP_Bar_class
extends Panel

@export var True_name:String
@export var Boxer_name:Label
@export var Stun:Panel
@export var Black_BOX:ColorRect
@export var HP_progress_bar:ColorRect
@export var GHOST_progress_bar:ColorRect
@export var STUN_progress_bar:ColorRect

@export var Stamina_progress_bar:ColorRect
@export var Balance_progress_bar:ColorRect

@export_enum("-1: -1", "1: 1") var name_align: int = -1

@export var Color_MIN:Color
@export var Color_MAX:Color

var Real_HP:float = 1.0
var HP_value:float = 1.0
var old_HP_value:float = 1.0

var MIN:float = 0.0
var MAX:float = 1.0

var Koeff_:float = MAX
var koeff_speed:float = 0.0013

var stun_Event_:bool = false
var stun_control:bool = false

var stun_Koeff_:float = MAX
var stun_Koeff_speed:float = 0.005

#@export var STUN_Label_node:Node2D

var margin_x:float = 8.0
var side_shelf_x_pos:float = margin_x
var stun_shelf_x_pos:float

func _ready() -> void:
	# hide stun panel~
	Stun.modulate.a = MIN
	
	HP_progress_bar.modulate = Color_MAX
	
	# fix name label~
	if name_align > 0:
		Boxer_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		Stun.size_flags_horizontal = Control.SIZE_SHRINK_END
		
		Stamina_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_END
		Balance_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_END
		
		HP_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		GHOST_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		
		STUN_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_END
		
		stun_shelf_x_pos = margin_x + STUN_progress_bar.size.x
	else:
		side_shelf_x_pos = margin_x + Black_BOX.size.x
		prints("side_shelf_x_pos : ", side_shelf_x_pos)
		
		stun_shelf_x_pos = margin_x
	
	#Boxer_name.text = True_name + " *"

func reset(param_name:String) -> void:
	HP_progress_bar.scale.x = MAX
	GHOST_progress_bar.scale.x = MAX
	STUN_progress_bar.scale.x = MAX
	
	Stamina_progress_bar.scale.x = MAX
	Balance_progress_bar.scale.x = MAX
	
	HP_value = MAX
	old_HP_value = HP_value
	Real_HP = MAX
	
	Boxer_name.text = param_name

func _process(_delta: float) -> void:
	#prints("_process")
	
	# regen~
	
	if HP_value < old_HP_value:
		# shrink progress bar
		Koeff_ -= koeff_speed
		Koeff_ = clampf(Koeff_, MIN, MAX)
		GHOST_progress_bar.scale.x = lerpf(HP_value, old_HP_value, Koeff_ * Koeff_)
		old_HP_value = GHOST_progress_bar.scale.x
		#prints("GHOST_progress_bar.scale.x = ", GHOST_progress_bar.scale.x)
		
		if name_align < 0:
			GHOST_progress_bar.position.x = side_shelf_x_pos - GHOST_progress_bar.size.x * old_HP_value
			HP_progress_bar.position.x = side_shelf_x_pos - HP_progress_bar.size.x * HP_value
		
		if Koeff_ == MIN:
			old_HP_value = HP_value
	
	# stun_Event_
	if stun_Event_:
		if Stun.modulate.a < MAX:
			Stun.modulate.a += 0.10
		
		# shrink progress bar
		stun_Koeff_ -= stun_Koeff_speed
		stun_Koeff_ = clampf(stun_Koeff_, MIN, MAX)
		STUN_progress_bar.scale.x = lerpf(MIN, MAX, stun_Koeff_)
		#prints("GHOST_progress_bar.scale.x = ", GHOST_progress_bar.scale.x)
		
		if name_align > 0:
			STUN_progress_bar.position.x = stun_shelf_x_pos - STUN_progress_bar.size.x * stun_Koeff_
		
		if stun_control:
			if stun_Koeff_ < 0.3:
				stun_control = false
		
		if stun_Koeff_ == MIN:
			stun_Event_ = false
	else:
		if Stun.modulate.a > MIN:
			Stun.modulate.a -= 0.10

func CUT_HP_value(param_weight:int) -> void:
	var cut_value:float = float(param_weight) / 100.0
	HP_value -= cut_value
	HP_value = clampf(HP_value, MIN, MAX)
	HP_progress_bar.scale.x = HP_value #param_weight / 100.0
	Koeff_ = MAX
	Real_HP -= cut_value
	
	if HP_value < 0.7:
		var t = HP_value / 0.7 
		HP_progress_bar.modulate = lerp(Color_MIN, Color_MAX, t)
	else:
		HP_progress_bar.modulate = Color_MAX
	#prints("CUT_HP_value : ", HP_value)

func Start_STUN_Event(start_pos_x:float, start_pos_y:float) -> void:
	stun_Event_ = true
	stun_control = true
	
	stun_Koeff_ = MAX
	
	Stun.modulate.a = MIN

func Stop_STUN_Event() -> void:
	stun_Event_ = false
	stun_control = false
	
	stun_Koeff_ = MAX
	
	#Stun.modulate.a = MIN

func set_Stamina(param_value:float) -> void:
	var fixed_val:float = clampf(param_value, MIN, MAX)
	Stamina_progress_bar.scale.x = fixed_val

func set_Balance(param_value:float) -> void:
	var fixed_val:float = clampf(param_value, MIN, MAX)
	Balance_progress_bar.scale.x = fixed_val
