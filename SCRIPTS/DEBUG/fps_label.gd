## FPS - label~
class_name FPS_Label_class
extends Label

func _process(_delta: float) -> void:
	text = "FPS: %d" % Engine.get_frames_per_second()
