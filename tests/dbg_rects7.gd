extends SceneTree
# Сужаем источник: прячем/удаляем Drag_* панели у Boxer_RIGHT и смотрим на число ошибок.
var mode: String = "none"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		mode = args[0]
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	var br: Node = main.get_node("MATCH_MODE/Stage/AREA/Base_line/Boxer_RIGHT")
	if mode == "hide_drags":
		for ch in br.get_children():
			if str(ch.name).begins_with("Drag_"):
				ch.queue_free()
				print("freed ", ch.name)
	elif mode == "no_cross":
		var cnt := 0
		for n in main.find_children("*", "Control", true, false):
			if str(n.name).ends_with("_line"):
				n.queue_free(); cnt += 1
		print("freed cross lines ", cnt)
	for i in 120:
		await process_frame
	print("=== done mode=", mode, " ===")
	quit()
