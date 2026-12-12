## FPS - label~ + номер версии игры~
class_name FPS_Label_class
extends Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refresh()

func _process(_delta: float) -> void:
	_refresh()

func _refresh() -> void:
	text = Game_Version_class.fps_line(Engine.get_frames_per_second())
