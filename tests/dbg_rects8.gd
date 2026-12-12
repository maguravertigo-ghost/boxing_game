extends SceneTree
# Биссекция: прячем по одному прямому ребёнку Boxer_RIGHT и считаем ошибки Rect2.
var target: String = ""

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		target = args[0]
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	var br: Node = main.get_node("MATCH_MODE/Stage/AREA/Base_line/Boxer_RIGHT")
	if target != "":
		var n := br.get_node_or_null(target)
		if n:
			n.visible = false
			for c in n.find_children("*", "", true, false):
				if c is CanvasItem:
					c.visible = false
			print("hid ", target)
		else:
			print("MISSING ", target)
			push_error("missing")
	for i in 90:
		await process_frame
	print("=== done target=", target, " ===")
	quit()
