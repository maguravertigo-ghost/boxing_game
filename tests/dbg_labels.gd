extends SceneTree
# Проверка: лейбл версии в главном меню и строка версии в FPS-счётчике.
func _initialize() -> void:
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	for i in 30: await process_frame
	var vl = main.get_node_or_null("HUD/MAIN_MENU/Version_Label")
	print("Version_Label = ", vl, " text='", vl.text if vl else "", "' visible=", vl.is_visible_in_tree() if vl else false, " size=", vl.size if vl else Vector2.ZERO)
	var fl = main.find_child("FPS_Label", true, false)
	print("FPS_Label = ", fl, " text='", fl.text if fl else "")
	print("short=", Game_Version_class.short(), " full=", Game_Version_class.full())
	quit()
