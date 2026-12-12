## Pause Button~
class_name Pause_bttn_class
extends Control

@export var Stage_link:Control
@export var Pause_HUD:Control
@export var Crowd:TextureRect

@export var Container_obj:Control

@export var HOT_SPOT:Hot_Spot_class

@export var Pressed_texture:TextureRect
@export var Idle_texture:TextureRect

@export var is_Disabled:bool = false

var game_paused:bool = false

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
	Pause_HUD.visible = false
	
	HOT_SPOT.hovered.connect(mouse_enter)
	HOT_SPOT.unhovered.connect(mouse_exit)
	HOT_SPOT.pressed.connect(mouse_pressed)
	HOT_SPOT.released.connect(mouse_released)
	
	init_bttn()
	
	if is_Disabled:
		state = DISABLED

func init_bttn() -> void:
	base_scale = ZOOM_MIN_scale
	Pressed_texture.visible = false
	Idle_texture.visible = true

func switch_pause(param_flag:bool) -> void:
	game_paused = param_flag
	
	var Match_Process_link:MATCH_PROCESS_class = G.GAME_MANAGER.MATCH_PROCESS
	
	if game_paused:
		Stage_link.process_mode = Node.PROCESS_MODE_DISABLED # stage container~
		Match_Process_link.process_mode = Node.PROCESS_MODE_DISABLED # MATCH_PROCESS_class
		# boxers~
		G.GAME_MANAGER.Boxer_LEFT.process_mode = Node.PROCESS_MODE_DISABLED
		G.GAME_MANAGER.Boxer_RIGHT.process_mode = Node.PROCESS_MODE_DISABLED
		# match HUD~
		G.GAME_MANAGER.MATCH_HUD.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		Stage_link.process_mode = Node.PROCESS_MODE_ALWAYS # stage container~
		Match_Process_link.process_mode = Node.PROCESS_MODE_ALWAYS # MATCH_PROCESS_class
		# boxers~
		G.GAME_MANAGER.Boxer_LEFT.process_mode = Node.PROCESS_MODE_ALWAYS
		G.GAME_MANAGER.Boxer_RIGHT.process_mode = Node.PROCESS_MODE_ALWAYS
		# match HUD~
		G.GAME_MANAGER.MATCH_HUD.process_mode = Node.PROCESS_MODE_ALWAYS
	
	Pause_HUD.visible = game_paused
	
	# show/hide Home bttn if one fight match~
	if Match_Process_link.match_type == MATCH_PROCESS_class.type.ONE_FIGHT_MATCH:
		Match_Process_link.Go_Home_bttn.visible = game_paused
	
	Pressed_texture.visible = game_paused
	Idle_texture.visible = !game_paused
	
	var anim_texture:AnimatedTexture = Crowd.texture as AnimatedTexture
	anim_texture.pause = game_paused

func mouse_enter() -> void:
	is_over = true
	#prints("mouse_enter()~")

func mouse_exit() -> void:
	is_over = false
	#prints("mouse_exit()~")

func mouse_pressed() -> void:
	is_pressed = true
	Pressed_texture.visible = true
	Idle_texture.visible = false
	#prints("mouse_pressed()~")

func mouse_released() -> void:
	is_pressed = false
	Pressed_texture.visible = false
	Idle_texture.visible = true
	
	#base_bttn_release.emit()
	#prints("mouse_released()~")
	
	switch_pause(!game_paused)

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
