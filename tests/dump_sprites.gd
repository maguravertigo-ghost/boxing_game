extends SceneTree
# Дамп: мировой квад каждого спрайта боксёра -> JSON (для офлайн-рендера в PIL)
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.position = Vector2(180, 0)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 5: await process_frame
	var pose := "base"
	if OS.get_cmdline_user_args().size() > 0:
		pose = OS.get_cmdline_user_args()[0]
		if pose == "block":
			b.L_ARM_Controller.to_base(); b.R_ARM_Controller.to_base()
			b.L_ARM_Controller.to_BLOCK(1000.0, 1.0); b.R_ARM_Controller.to_BLOCK(1000.0, 1.0)
		elif pose == "release":
			b.L_ARM_Controller.to_base(); b.R_ARM_Controller.to_base()
			b.L_ARM_Controller.accuracy_MIN_angle = 0.0; b.L_ARM_Controller.accuracy_MAX_angle = 0.0
			b.L_ARM_Controller.to_RELEASE(1000.0, 1.0)
		elif pose == "uppercut_windup":
			b.L_ARM_Controller.to_WINDUP_UPPERCUT(1000.0, 1.0)
		elif pose == "legacy_base":
			b.L_ARM_Controller.set_process(false); b.R_ARM_Controller.set_process(false)
			b.target_L_ARM.is_interpolating = false
			b.target_R_ARM.is_interpolating = false
			b.target_L_ARM.move_to_position(b.LA_base, 0.0)
			b.target_R_ARM.move_to_position(b.RA_base, 0.0)
			for i in 5: await process_frame
		elif pose == "uppercut_release":
			b.L_ARM_Controller.to_WINDUP_UPPERCUT(1000.0, 1.0)
			b.L_ARM_Controller.to_RADIAL_UPPERCUT(1000.0, 1.0)
		if pose != "base":
			for i in 30: await process_frame
	var items := []
	_collect(b.get_node("BOXER"), items)
	var out := FileAccess.open("/tmp/sprites_%s.json" % pose, FileAccess.WRITE)
	out.store_string(JSON.stringify(items))
	out.close()
	print("dumped ", items.size(), " sprites for pose ", pose)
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
