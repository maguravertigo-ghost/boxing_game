extends SceneTree
# Проба: ищем Control-ы (и прочие CanvasItem) с отрицательным размером,
# из-за которых в консоли появляется "Rect2 size is negative, this is not supported".
# Запуск:
#   godot --headless --path . -s tests/dbg_rects.gd [-- frames]

var frames: int = 120

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		frames = int(args[0])

	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)

	for i in frames:
		await process_frame

	print("==== RECT SCAN (после ", frames, " кадров) ====")
	var bad: int = _walk(main)
	print("==== отрицательных размеров: ", bad, " ====")
	quit()

func _walk(n: Node) -> int:
	var bad: int = 0
	if n is Control:
		var c := n as Control
		var s := c.size
		if s.x < -0.01 or s.y < -0.01:
			bad += 1
			print("[Control] ", str(c.get_path()), " size=", s,
				" pos=", c.position, " min=", c.get_combined_minimum_size(),
				" anchors=", c.anchor_left, ",", c.anchor_top, ",", c.anchor_right, ",", c.anchor_bottom,
				" offsets=", c.offset_left, ",", c.offset_top, ",", c.offset_right, ",", c.offset_bottom)
	if n is Sprite2D:
		var sp := n as Sprite2D
		if sp.texture != null:
			var ts := sp.texture.get_size()
			if ts.x <= 0.0 or ts.y <= 0.0:
				bad += 1
				print("[Sprite2D] ", str(sp.get_path()), " texture size=", ts)
	if n is NinePatchRect:
		var npr := n as NinePatchRect
		if npr.size.x < 0.0 or npr.size.y < 0.0:
			bad += 1
			print("[NinePatchRect] ", str(npr.get_path()), " size=", npr.size)
	for ch in n.get_children():
		bad += _walk(ch)
	return bad
