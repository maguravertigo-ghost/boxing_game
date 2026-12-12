## RANKINGS~ Rating - roster string~ and button~
class_name Championship_String_class
extends Control

@export var Container_obj:Control

@export var HOT_SPOT:Hot_Spot_class

@export var Body_Rect:ColorRect

@export var Boxer_string:Label

@export var Base_Color:Color = Color.DARK_SLATE_GRAY
@export var Self_Color:Color = Color.DODGER_BLUE
@export var Oppo_Color:Color = Color.DARK_ORANGE

enum types{ UNAVALABLE, SELF, OPPONENT }

@export var is_Disabled:bool = false

var is_pressed:bool = false
var is_over:bool = false

enum { WAIT, ZOOM_IN, ACTIVE, ZOOM_OUT, DISABLED }
var state:int = WAIT

var MIN:float = 0.0
var MAX:float = 1.0

var _Koeff:float = MIN
var koeff_speed:float = 0.08

var ZOOM_MIN_scale:float = 1.0
var ZOOM_MAX_scale:float = 1.12

var base_scale:float = ZOOM_MIN_scale:
	set(value):
		base_scale = value
		Container_obj.scale = Vector2(base_scale, MAX)
	get:
		return base_scale

#signal base_bttn_mouse_enter
signal base_bttn_release

func _ready() -> void:
	Container_obj.custom_minimum_size = size
	Container_obj.pivot_offset = size / 2.0
	
	HOT_SPOT.hovered.connect(mouse_enter)
	HOT_SPOT.unhovered.connect(mouse_exit)
	HOT_SPOT.pressed.connect(mouse_pressed)
	HOT_SPOT.released.connect(mouse_released)
	
	init_bttn()
	
	if is_Disabled:
		state = DISABLED

func set_Caption(param_Caption:String, param_type:int) -> void:
	Boxer_string.text = param_Caption
	# types{ UNAVALABLE, SELF, OPPONENT }
	match param_type:
		types.UNAVALABLE:
			Body_Rect.modulate = Base_Color
		types.SELF:
			Body_Rect.modulate = Self_Color
		types.OPPONENT:
			Body_Rect.modulate = Oppo_Color

func init_bttn() -> void:
	base_scale = ZOOM_MIN_scale

func mouse_enter() -> void:
	is_over = true

func mouse_exit() -> void:
	is_over = false

func mouse_pressed() -> void:
	is_pressed = true

func mouse_released() -> void:
	is_pressed = false
	
	if is_over:
		base_bttn_release.emit()

func _process(_delta: float) -> void:
	if state == DISABLED:
		return
	
	match state:
		WAIT:
			if is_over:
				state = ZOOM_IN
			
		ZOOM_IN:
			_Koeff += koeff_speed
			_Koeff = clampf(_Koeff, MIN, MAX)
			
			base_scale = lerpf(ZOOM_MIN_scale, ZOOM_MAX_scale, _Koeff)
			if _Koeff == MAX:
				
				state = ACTIVE
		
		ACTIVE:
			if not is_over:
				is_pressed = false
				
				state = ZOOM_OUT
			
		ZOOM_OUT:
			_Koeff -= koeff_speed
			_Koeff = clampf(_Koeff, MIN, MAX)
			
			base_scale = lerpf(ZOOM_MIN_scale, ZOOM_MAX_scale, _Koeff)
			if _Koeff == MIN:
				
				state = WAIT
		
		DISABLED:
			pass
