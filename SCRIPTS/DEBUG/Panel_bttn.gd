## Базовый Dragable маркер
class_name Panel_bttn_class
extends Panel

var is_pressed: bool = false

var button_index:int = -1

signal panel_button_is_pressed(param_bttn_index:int)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


# === GUI ===
func _gui_input(event: InputEvent) -> void:
	#print("Drag_Marker: _gui_input called! event: ", event)  # ← проверка
	
	#if prefix_str == "H":
		#prints("INN!")
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_pressed = true
				
				panel_button_is_pressed.emit(button_index)
			else:
				is_pressed = false
