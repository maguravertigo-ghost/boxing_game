extends SceneTree
# Дамп произвольной позы: -- Lmag Lang Rmag Rang  (углы в ГРАДУСАХ)
var b: Rigid_Boxer_class
func _initialize() -> void:
	var args = OS.get_cmdline_user_args()
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.position = Vector2(180, 0)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 5: await process_frame
	b.L_ARM_Controller.set_process(false); b.R_ARM_Controller.set_process(false)
	var lm = float(args[0]); var la = deg_to_rad(float(args[1]))
	var rm = float(args[2]); var ra = deg_to_rad(float(args[3]))
	b.L_Arm_Marker._reset_Marker(lm, la)
	b.R_Arm_Marker._reset_Marker(rm, ra)
	for i in 3: await process_frame
	var items := []
	_collect(b.get_node("BOXER"), items)
	var out := FileAccess.open("/tmp/sprites_custom.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(items)); out.close()
	print("dumped custom ", lm, "/", args[1], " | ", rm, "/", args[3])
	quit()

func _collect(n: Node, items: Array) -> void:
	if n is Sprite2D and n.visible and n.texture != null:
		var s: Sprite2D = n
		var tsize: Vector2 = s.texture.get_size()
		var rect := Rect2(-tsize * 0.5 + s.offset, tsize)
		var xf: Transform2D = s.get_global_transform()
		var corners := [xf * rect.position, xf * Vector2(rect.end.x, rect.position.y), xf * rect.end, xf * Vector2(rect.position.x, rect.end.y)]
		var quad := []
		for c: Vector2 in corners: quad.append([c.x, c.y])
		items.append({"path": s.texture.resource_path, "quad": quad, "z": s.z_index, "node": str(s.get_path())})
	for c in n.get_children(): _collect(c, items)
