extends SceneTree
# Проба 5: перебираем ВСЕ Control и вызываем has_point / set_default_cursor_shape,
# чтобы поймать отрицательный global rect (движок печатает 'Rect2 size is negative').
# Печатаем виновника сразу после ошибки, чтобы стек совпадал.
#   godot --headless --path . -s tests/dbg_rects5.gd

var found: int = 0

func _initialize() -> void:
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame

	print("=== перебор Control ===")
	_walk(main)
	print("=== найдено: ", found, " ===")
	quit()

func _walk(n: Node) -> void:
	if n is Control:
		var c := n as Control
		var gr := c.get_global_rect()
		print("CHK ", c.get_path(), " size=", c.size, " gsize=", gr.size, " scale=", c.get_global_transform().get_scale(), " vis=", c.is_visible_in_tree())
		if gr.size.x < 0.0 or gr.size.y < 0.0:
			found += 1
		if c.is_visible_in_tree():
			c.has_point(Vector2(10, 10)) # именно здесь движок ругается
	for ch in n.get_children():
		_walk(ch)
