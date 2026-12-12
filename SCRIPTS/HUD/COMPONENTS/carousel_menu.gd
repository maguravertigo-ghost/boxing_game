## Carousel menu - choose one - selector~
class_name Carousel_Menu_class
extends VBoxContainer

@export var ITEMS_ARR:Array[Base_Button_class]

enum { NONE, CAREER, FAST_MATCH }
#var category:int = NONE

var choose_index:int = -1 # not set yet~

func _ready() -> void:
	# connect buttons to signals~
	var bttn_index:int = 0
	for Base_bttn_link:Base_Button_class in ITEMS_ARR:
		bttn_index += 1
		if Base_bttn_link.is_Disabled == false:
			match bttn_index:
				CAREER:
					Base_bttn_link.base_bttn_release.connect(Category_select.bind(CAREER))
				FAST_MATCH:
					Base_bttn_link.base_bttn_release.connect(Category_select.bind(FAST_MATCH))

func Category_select(param_category:int) -> void:
	match param_category:
		CAREER:
			prints(": CAREER is selected~!!!")
		FAST_MATCH:
			prints(": FAST_MATCH is selected~!!!")
