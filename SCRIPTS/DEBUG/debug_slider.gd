## change koeff~
class_name Debug_Slider_class
extends HBoxContainer

@export var Slider_link:HSlider
@export var Label_link:Label

signal slider_was_moved


func construct(param_value:float) -> void:
	Label_link.text = str(param_value)
	Slider_link.value = param_value
	
	Slider_link.drag_ended.connect(Drag_complete)

func Drag_complete(_param) -> void:
	Label_link.text = str(Slider_link.value)
	slider_was_moved.emit()
