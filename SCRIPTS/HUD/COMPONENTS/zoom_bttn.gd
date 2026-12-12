## Base Button class for: Arrow bttn / Icon bttn / Base bttn
class_name Zoom_bttn_class
extends Control

@export var Debug_Label:Label

@export var autostart_timer:int = 0
var is_autostart_button:bool = false

@export var Container_obj:Control

@export var HOT_SPOT:Hot_Spot_class

@export var Pressed_texture:TextureRect
@export var Idle_texture:TextureRect

@export var is_Disabled:bool = false
@export var Toggle_Behaviour:bool = true
@export var is_Toggle_bttn:bool = false
var toggle_is_on:bool = false

var is_pressed:bool = false
var is_over:bool = false

enum S{ WAIT, ZOOM_IN, ACTIVE, ZOOM_OUT, DISABLED }
var state:int = S.WAIT
var S_keys:Array = []

var MIN:float = 0.0
var MAX:float = 1.0

var _Koeff:float = MIN
var koeff_speed:float = 0.1

var ZOOM_MIN_scale:float = 0.9
var ZOOM_MAX_scale:float = MAX

var base_scale:float = ZOOM_MIN_scale:
	set(value):
		base_scale = value
		Container_obj.scale = Vector2(base_scale,base_scale)
	get:
		return base_scale

signal base_bttn_release
signal base_bttn_is_Toggled
signal base_bttn_is_Untoggled

func _ready() -> void:
	S_keys = S.keys()
	
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	Container_obj.custom_minimum_size = size
	Container_obj.pivot_offset = size / 2.0
	
	HOT_SPOT.hovered.connect(mouse_enter)
	HOT_SPOT.unhovered.connect(mouse_exit)
	HOT_SPOT.pressed.connect(mouse_pressed)
	HOT_SPOT.released.connect(mouse_released)
	
	init_bttn()

func init_bttn() -> void:
	switch_idle()
	
	if autostart_timer > 0:
		is_autostart_button = true
	
	if is_Toggle_bttn:
		toggle_is_on = false
	
	HOT_SPOT.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	HOT_SPOT.visible = true
	
	base_scale = ZOOM_MIN_scale
	
	is_pressed = false
	is_over = false
	is_Disabled = false
	
	state = S.WAIT
	_Koeff = MIN

func mouse_enter() -> void:
	if is_Disabled: return
	
	is_over = true

func mouse_exit() -> void:
	if is_Disabled: return
	
	is_over = false

func mouse_pressed() -> void:
	if is_Disabled: return
	
	is_pressed = true
	
	if not Toggle_Behaviour:
		if is_Toggle_bttn:
			if not toggle_is_on:
				switch_pressed()
				toggle_is_on = true
				base_bttn_is_Toggled.emit()
			else:
				switch_idle()
				toggle_is_on = false
				base_bttn_is_Untoggled.emit()
			return
	else:
		# simulate toggle~
		prints("Test: # simulate toggle~ A")
		is_Disabled = true
		base_bttn_release.emit()
		disable_self()
		
		switch_pressed()
		return
	
	switch_pressed()

func mouse_released() -> void:
	if is_Disabled: return
	
	is_pressed = false
	
	if not Toggle_Behaviour:
		if is_Toggle_bttn: return
	
		switch_idle()
	
	if is_over:
		base_bttn_release.emit()
	else:
		switch_idle()

func switch_idle() -> void:
	Idle_texture.visible = true
	Pressed_texture.visible = false

func switch_pressed() -> void:
	Idle_texture.visible = false
	Pressed_texture.visible = true

func disable_self() -> void:
	HOT_SPOT.mouse_default_cursor_shape = Control.CURSOR_ARROW
	HOT_SPOT.visible = false

func switch_Toggled(param_flag:bool) -> void:
	if not is_Toggle_bttn:
		return
	
	if param_flag:
		switch_pressed()
		toggle_is_on = true
	else:
		switch_idle()
		toggle_is_on = false

func enable_self() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	init_bttn()

func _process(_delta: float) -> void:
	if autostart_timer > 0:
		autostart_timer -= 1
		if autostart_timer == 0:
			base_bttn_release.emit()
	
	if Debug_Label:
		Debug_Label.text = "S:" + S_keys[state]
	
	if state == S.DISABLED:
		return
	
	match state:
		S.WAIT:
			if is_over: # mouse over the button area~
				
				state = S.ZOOM_IN
			
		S.ZOOM_IN: # ZOOM in bttn~
			_Koeff += koeff_speed
			_Koeff = clampf(_Koeff, MIN, MAX)
			
			base_scale = lerpf(ZOOM_MIN_scale, ZOOM_MAX_scale, _Koeff)
			if _Koeff == MAX:
				
				if is_Disabled:
					state = S.DISABLED
					
					return
				
				state = S.ACTIVE
		
		S.ACTIVE:
			if not is_over: # mouse leaves the button area~
				state = S.ZOOM_OUT
				
				if not is_Toggle_bttn:
					if is_pressed:
						switch_idle()
			
		S.ZOOM_OUT: # ZOOM out bttn~
			_Koeff -= koeff_speed
			_Koeff = clampf(_Koeff, MIN, MAX)
			
			base_scale = lerpf(ZOOM_MIN_scale, ZOOM_MAX_scale, _Koeff)
			if _Koeff == MIN:
				
				state = S.WAIT
