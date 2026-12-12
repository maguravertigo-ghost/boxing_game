## Stun Baloon events
class_name Stun_Popup_class
extends Node2D

@export var STUN_Logo:TextureRect

var MIN:float = 0.0
var MAX:float = 1.0

var Koeff_:float = MAX
var koeff_speed:float = 0.02
var koeff_out_speed:float = 0.0155

var Start_shelf_y:float
var Final_shelf_y:float

var move_distance:float = 100.0

enum { APPEAR, FADE_OUT }
var state:int = APPEAR

func _ready() -> void:
	# set alpha~
	Koeff_ = MAX
	modulate.a = MIN
	
	Start_shelf_y = global_position.y - move_distance
	Final_shelf_y = global_position.y
	
	#z_index = 2300
	#z_as_relative = false

func _process(_delta: float) -> void:
	match state:
		APPEAR:
			#prints("_process(_delta: INN~~")
			# shrink progress bar
			Koeff_ -= koeff_speed
			Koeff_ = clampf(Koeff_, MIN, MAX)
			position.y = lerpf(Start_shelf_y, Final_shelf_y, Koeff_ * Koeff_)
			modulate.a = lerpf(MIN, MAX, MAX - Koeff_)
			
			if Koeff_ == MIN:
				Koeff_ = MAX
				
				state = FADE_OUT
		FADE_OUT:
			# dissappear~ hide alpha~
			Koeff_ -= koeff_out_speed
			Koeff_ = clampf(Koeff_, MIN, MAX)
			modulate.a = lerpf(MIN, MAX, Koeff_)
			
			if Koeff_ == MIN:
				
				queue_free()
