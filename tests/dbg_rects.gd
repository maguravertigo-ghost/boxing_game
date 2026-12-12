extends SceneTree
# Проба: ищем Control-ы (и прочие CanvasItem) с отрицательным размером,
# из-за которых в консоли появляется "Rect2 size is negative, this is not supported".
# Скан идёт КАЖДЫЙ кадр, печатается только первое появление проблемы у ноды.
# Запуск:
#   godot --headless --path . -s tests/dbg_rects.gd [-- frames]

var frames: int = 180
var reported: Dictionary = {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		frames = int(args[0])

	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	_walk(main, -1) # сразу после инстанса - до первого кадра~

	for i in frames:
		await process_frame
		_walk(main, i)

	print("==== скан закончен, кадров: ", frames, ", проблемных нод: ", reported.size(), " ====")
	for k in reported:
		print("  ", k)
	quit()

func _walk(n: Node, frame: int) -> void:
	if n is Control:
		var c := n as Control
		var s := c.size
		if s.x < -0.01 or s.y < -0.01:
			var key := str(c.get_path())
			if not reported.has(key):
				reported[key] = true
				print("[Control f", frame, "] ", key, " size=", s,
					" pos=", c.position, " min=", c.get_combined_minimum_size(),
					" anchors=", c.anchor_left, ",", c.anchor_top, ",", c.anchor_right, ",", c.anchor_bottom,
					" offsets=", c.offset_left, ",", c.offset_top, ",", c.offset_right, ",", c.offset_bottom,
					" visible=", c.visible, " parent=", c.get_parent().get_class())
	if n is Sprite2D:
		var sp := n as Sprite2D
		if sp.texture != null:
			var ts := sp.texture.get_size()
			if ts.x <= 0.0 or ts.y <= 0.0:
				var key2 := "SPR " + str(sp.get_path())
				if not reported.has(key2):
					reported[key2] = true
					print("[Sprite2D f", frame, "] ", key2, " texture size=", ts, " region=", sp.region_rect)
	for ch in n.get_children():
		_walk(ch, frame)
