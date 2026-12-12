## Catches mouse click~
class_name Mouse_Event_Catcher_class
extends Control

var is_pressed:bool = false

signal mouse_is_pressed
signal mouse_is_released

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_pressed = true
				mouse_is_pressed.emit()
			else:
				is_pressed = false
				mouse_is_released.emit()
