extends SceneTree
# Ищем Control, у которого ОТРИЦАТЕЛЬНЫЙ глобальный rect (напр. из-за scale.x = -1 у родителя).
var frames: int = 30
var seen: Dictionary = {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		frames = int(args[0])
	node_added.connect(_on_added)
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	for i in frames:
		await process_frame
		_scan(root)
	root.print_tree_pretty()
	print("==== итог: ", seen.size(), " ====")
	quit()

func _on_added(n: Node) -> void:
	if n is Control:
		_call_deferred(_scan_one, n)

func _call_deferred(f: Callable, a) -> void:
	f.call_deferred(a)

func _scan(n: Node) -> void:
	if n is Control:
		_scan_one(n)
	for ch in n.get_children():
		_scan(ch)

func _scan_one(n) -> void:
	if not is_instance_valid(n):
		return
	var c := n as Control
	var gr := c.get_global_rect()
	var s := c.size
	if gr.size.x < -0.01 or gr.size.y < -0.01 or s.x < -0.01 or s.y < -0.01:
		var key := str(c.get_path())
		if not seen.has(key):
			seen[key] = true
			print("[NEG] ", key, " size=", s, " global=", gr, " scale=", c.get_global_transform().get_scale(),
				" visible=", c.is_visible_in_tree(), " parent=", c.get_parent().get_class())
