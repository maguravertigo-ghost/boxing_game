extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	for i in 3: await process_frame
	for legacy in [b.target_L_ARM,b.target_R_ARM,b.target_Head,b.target_Body,b.target_L_LEG,b.target_R_LEG]:
		legacy.set_process(false)
	# левый боксёр
	var m = b.L_Arm_Marker
	print("== LEFT boxer, flip_elbow=", m.flip_elbow, " max_len=", m.max_len)
	for tgt in [Vector2(60,-130), Vector2(80,-140), Vector2(160,-100), Vector2(40,-40)]:
		m.position = tgt
		m.solve_2bone_ik()
		var fist = m.Fist_node.global_position - b.get_node("BOXER/BODY").global_position
		print("  target=", tgt, " -> fist_local=", fist, " err=", (fist-tgt).length(), " elbow_rot_deg=", snapped(rad_to_deg(m.Forearm_node.rotation),0.1))
	# теперь боксёр зеркальный (правый): эмулируем scale.x=-1
	b.scale = Vector2(-1,1)
	var m2 = b.R_Arm_Marker
	print("== RIGHT (mirrored root), flip_elbow=", m2.flip_elbow)
	for tgt in [Vector2(60,-130), Vector2(160,-100)]:
		m2.position = tgt
		m2.solve_2bone_ik()
		var fist = m2.Fist_node.global_position - b.get_node("BOXER/BODY").global_position
		print("  target=", tgt, " -> fist_local=", fist, " err=", (fist-tgt).length())
	quit()
