extends SceneTree
# Биссекция по крупным веткам Main: какая ветка даёт ошибки Rect2.
var target: String = ""

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		target = args[0]
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	if target != "":
		var n := main.get_node_or_null(target)
		if n:
			for c in n.find_children("*", "", true, false):
				if c is CanvasItem:
					c.visible = false
			n.visible = false
			print("hid ", target)
		else:
			print("MISSING ", target)
	for i in 60:
		await process_frame
	print("=== done target=", target, " ===")
	quit()
