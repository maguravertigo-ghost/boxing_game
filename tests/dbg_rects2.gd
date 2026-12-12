extends SceneTree
# Проба: ловим момент, когда у Control появляется отрицательный размер
# (в консоли "Rect2 size is negative ... has_point").
# Подписываемся на сигнал 'resized' у всех Control и печатаем виновника сразу.
#   godot --headless --path . -s tests/dbg_rects2.gd [-- frames]

var frames: int = 240
var hooked: Dictionary = {}
var reported: Dictionary = {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		frames = int(args[0])

	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)

	for i in frames:
		await process_frame
		_hook(root)

	print("==== готово: кадров ", frames, ", поймано ", reported.size(), " ====")
	for k in reported:
		print("  ", k)
	quit()

func _hook(n: Node) -> void:
	if n is Control and not hooked.has(n):
		hooked[n] = true
		var c := n as Control
		c.resized.connect(_on_resized.bind(c))
		_check(c)
	for ch in n.get_children():
		_hook(ch)

func _on_resized(c: Control) -> void:
	_check(c)

func _check(c: Control) -> void:
	var s := c.size
	if s.x < -0.01 or s.y < -0.01:
		var key := str(c.get_path())
		if not reported.has(key):
			reported[key] = true
			print("[NEG] ", key, " size=", s, " min=", c.get_combined_minimum_size(),
				" parent=", c.get_parent().get_class(), " visible=", c.visible)
