extends Control

@export var Slider_link:VSlider
@export var Container_Node:Node2D

var base_position:Vector2
var MAX_position:Vector2

func _ready() -> void:
	Slider_link.value_changed.connect(move_Roster)
	base_position = Container_Node.global_position
	MAX_position = base_position
	MAX_position.y += 1000

func move_Roster(param) -> void:
	var _koeff:float = Slider_link.value / 100.0 # 1.0 - 
	#prints("_koeff : ", _koeff)
	Container_Node.position = lerp(base_position, MAX_position, _koeff)
