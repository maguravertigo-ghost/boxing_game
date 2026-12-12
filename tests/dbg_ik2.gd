extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	await process_frame
	for m in b.Markers_ARR: m.set_process(false)
	print("=== НЕзеркальный боксёр (L) === проверим в системе BODY ===")
	_probe(b.L_Arm_Marker, "BOXER/BODY/L_ARM/L_FOREARM/L_FIST", "BOXER/BODY")
	b.scale = Vector2(-1, 1)
	print("=== ЗЕРКАЛЬНЫЙ боксёр (scale.x = -1), тот же маркер ===")
	_probe(b.L_Arm_Marker, "BOXER/BODY/L_ARM/L_FOREARM/L_FIST", "BOXER/BODY")
	quit()
func _probe(mk, fist_path, body_path) -> void:
	var fist: Node2D = b.get_node(fist_path)
	var body: Node2D = b.get_node(body_path)
	for tgt in [Vector2(60,-130), Vector2(160,-100), Vector2(40,-40)]:
		mk.position = tgt
		mk.solve_2bone_ik()
		var fist_body_local: Vector2 = body.to_local(fist.global_position)
		print("  target=", tgt, " -> fist(body-local)=", fist_body_local, " err=", (fist_body_local - tgt).length())
