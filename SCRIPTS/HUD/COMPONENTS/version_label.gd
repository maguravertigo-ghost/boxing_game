## Лейбл версии игры~ (главное меню, внизу по центру)
class_name Version_Label_class
extends Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	text = Game_Version_class.full()
