extends SceneTree
# Реальный старт игры: главное меню -> (ждём fade in) -> смотрим видимость HUD/лейбла
func _initialize() -> void:
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	for i in 240: await process_frame
	var gm = main.get_node("GAME_MANAGER")
	var mm: Control = main.get_node("HUD/MAIN_MENU")
	var vl: Label = main.get_node("HUD/MAIN_MENU/Version_Label")
	print("t=240 current_HUD=", gm.HS_keys[gm.current_HUD], " | MAIN_MENU vis=", mm.is_visible_in_tree(), " | Version_Label text='", vl.text, "' vis=", vl.is_visible_in_tree())
	if not mm.is_visible_in_tree():
		gm.HUD_Switch(gm.constructor.MAIN_MENU if false else gm.MAIN_MENU)
		for i in 60: await process_frame
		print("после HUD_Switch(MAIN_MENU): vis=", mm.is_visible_in_tree(), " label vis=", vl.is_visible_in_tree())
	quit()
