## Interface Base button~
class_name Base_Button_class
extends Control

@export var Container_obj:Control

@export var HOT_SPOT:Hot_Spot_class

@export var Pressed_texture:Panel
@export var Idle_texture:Panel
@export var Caption:Label

@export var Bttn_text:String
@export var Font_size:int = 48

@export var Base_Color:Color = Color.WHITE
@export var Press_Color:Color = Color.RED

@export var Face_Color:Color = Color("ff0033")
@export var Bottom_Color:Color = Color("a60d25")

@export var Pale_Color:Color = Color.DIM_GRAY
@export var Gray_Color:Color = Color.GRAY

@export var is_Disabled:bool = false

var is_pressed:bool = false
var is_over:bool = false

enum { WAIT, ZOOM_IN, ACTIVE, ZOOM_OUT, DISABLED }
var state:int = WAIT

var MIN:float = 0.0
var MAX:float = 1.0

var _Koeff:float = MIN
var koeff_speed:float = 0.08

var ZOOM_MIN_scale:float = 0.9
var ZOOM_MAX_scale:float = MAX

var base_scale:float = ZOOM_MIN_scale:
	set(value):
		base_scale = value
		Container_obj.scale = Vector2(base_scale,base_scale)
	get:
		return base_scale

#signal base_bttn_mouse_enter
signal base_bttn_release

func _ready() -> void:
	## Пример использования
	#var hex = rgb_to_hex(128, 34, 204)  # "#8022cc"
	#var rgb = hex_to_rgb("#8022cc")      # { "r": 128, "g": 34, "b": 204, "a": 1.0 }
	
	var hex = G.rgb_to_hex(139, 132, 97)
	prints("COLOR TEST face: ",hex) # 8b8461
	var hex_2 = G.rgb_to_hex(102, 51, 102) # 102, 51, 102
	prints("COLOR TEST bottom: ",hex_2) # 631b70
	
	Container_obj.custom_minimum_size = size
	Container_obj.pivot_offset = size / 2.0
	
	HOT_SPOT.hovered.connect(mouse_enter)
	HOT_SPOT.unhovered.connect(mouse_exit)
	HOT_SPOT.pressed.connect(mouse_pressed)
	HOT_SPOT.released.connect(mouse_released)
	
	init_bttn(Bttn_text)
	
	if is_Disabled:
		state = DISABLED
		
		Pressed_texture.modulate = Pale_Color
		Idle_texture.modulate = Pale_Color
		Caption.add_theme_color_override("font_color", Gray_Color)
	else:
		Pressed_texture.modulate = Bottom_Color
		Idle_texture.modulate = Face_Color
		Caption.add_theme_color_override("font_color", Base_Color)
	
	Caption.add_theme_font_size_override("font_size", Font_size)

func init_bttn(param_Caption_text:String) -> void:
	Caption.text = param_Caption_text
	
	base_scale = ZOOM_MIN_scale
	Pressed_texture.visible = false
	Idle_texture.visible = true

func mouse_enter() -> void:
	is_over = true

func mouse_exit() -> void:
	is_over = false

func mouse_pressed() -> void:
	is_pressed = true
	Pressed_texture.visible = true
	Idle_texture.visible = false
	
	Caption.add_theme_color_override("font_color", Press_Color)

func mouse_released() -> void:
	is_pressed = false
	Pressed_texture.visible = false
	Idle_texture.visible = true
	
	Caption.add_theme_color_override("font_color", Base_Color)
	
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
				#base_bttn_mouse_enter.emit()
				
				state = ACTIVE
		
		ACTIVE:
			if not is_over:
				Pressed_texture.visible = false
				Idle_texture.visible = true
				is_pressed = false
				
				Caption.add_theme_color_override("font_color", Base_Color)
				
				state = ZOOM_OUT
			
		ZOOM_OUT:
			_Koeff -= koeff_speed
			_Koeff = clampf(_Koeff, MIN, MAX)
			
			base_scale = lerpf(ZOOM_MIN_scale, ZOOM_MAX_scale, _Koeff)
			if _Koeff == MIN:
				#base_bttn_mouse_enter.emit()
				
				state = WAIT
		
		DISABLED:
			pass
