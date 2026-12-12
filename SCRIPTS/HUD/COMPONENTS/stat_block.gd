## Line of stats~
class_name Stat_block_class
extends Panel

@export var Caption:Label
@export var Units:HBoxContainer

func rebuild_UNITS(param_Caption:String, param_Units_val:int) -> void:
	Caption.text = param_Caption
	
	var MAX_Units:int = Units.get_child_count()
	var Units_ARR:Array = Units.get_children()
	
	var current_index:int = -1
	var target_index:int = param_Units_val - 1
	for Unit_Obj_link:Control in Units_ARR:
		current_index += 1
		var Color_Rect_link:ColorRect = Unit_Obj_link.get_child(1) as ColorRect
		if current_index > target_index:
			Color_Rect_link.visible = false
		else:
			Color_Rect_link.visible = true
	
