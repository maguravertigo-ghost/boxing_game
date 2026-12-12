## Parent class for all HUD elements~
class_name Base_HUD_class
extends Node

@export var Buttons_ARR:Array[Simple_Button_class] = []

func _Enable_HUD(_param_is_enabled:bool) -> void:
	pass

func Reinit_Buttons() -> void:
	for Simple_Bttn_Obj:Simple_Button_class in Buttons_ARR:
		if Simple_Bttn_Obj:
			Simple_Bttn_Obj.init_bttn()

func Hide_Button(param_Button:Simple_Button_class) -> void:
	param_Button.visible = false
	param_Button.process_mode = Node.PROCESS_MODE_DISABLED

func Show_Button(param_Button:Simple_Button_class) -> void:
	param_Button.visible = true
	param_Button.process_mode = Node.PROCESS_MODE_INHERIT

func toggle_signal(param_Button:Simple_Button_class, param_Callable:Callable) -> void:
	if !param_Button.base_bttn_is_Toggled.is_connected(param_Callable):
		param_Button.base_bttn_is_Toggled.connect(param_Callable)
	if !param_Button.base_bttn_is_Untoggled.is_connected(param_Callable):
		param_Button.base_bttn_is_Untoggled.connect(param_Callable)

func untoggle_signal(param_Button:Simple_Button_class, param_Callable:Callable) -> void:
	if param_Button.base_bttn_is_Toggled.is_connected(param_Callable):
		param_Button.base_bttn_is_Toggled.disconnect(param_Callable)
	if param_Button.base_bttn_is_Untoggled.is_connected(param_Callable):
		param_Button.base_bttn_is_Untoggled.disconnect(param_Callable)

func disconnect_signal(param_Button:Simple_Button_class, param_Callable:Callable) -> void:
	if param_Button.base_bttn_release.is_connected(param_Callable):
		param_Button.base_bttn_release.disconnect(param_Callable)

func connect_signal(param_Button:Simple_Button_class, param_Callable:Callable) -> void:
	if !param_Button.base_bttn_release.is_connected(param_Callable):
		param_Button.base_bttn_release.connect(param_Callable)
