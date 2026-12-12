extends SceneTree
# Проба 3: ловим Control с отрицательным размером в момент появления в дереве
# и на каждом 'resized' (сигнал ставим ДО добавления сцены через node_added).
#   godot --headless --path . -s tests/dbg_rects3.gd [-- frames]

var frames: int = 60
var reported: Dictionary = {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		frames = int(args[0])

	node_added.connect(_on_node_added)

	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)

	for i in frames:
		await process_frame

	print("==== готово: кадров ", frames, ", поймано ", reported.size(), " ====")
	for k in reported:
		print("  ", k)
	quit()

func _on_node_added(n: Node) -> void:
	if n is Control:
		var c := n as Control
		c.resized.connect(_check.bind(c))
		_check(c)

func _check(c: Control) -> void:
	if not is_instance_valid(c):
		return
	var s := c.size
	if s.x < -0.01 or s.y < -0.01:
		var key := str(c.get_path())
		if not reported.has(key):
			reported[key] = true
			print("[NEG] ", key, " size=", s, " min=", c.get_combined_minimum_size(),
				" parent=", c.get_parent().get_class() if c.get_parent() else "null", " visible=", c.visible)
