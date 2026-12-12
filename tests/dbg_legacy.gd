extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	for i in 3: await process_frame
	# отключаем НОВЫЕ маркеры - включаем СТАРЫЕ (как было до переделки)
	for m in b.Markers_ARR:
		m.set_process(false)
	for leg in b.Limbs_ARR:
		leg.set_process(true)
	b.target_L_ARM._rotate_to_angle(deg_to_rad(-5.592)); b.target_L_ARM.Vector_magnitude = 103.843
	b.target_R_ARM._rotate_to_angle(deg_to_rad(8.612)); b.target_R_ARM.Vector_magnitude = 87.771
	for i in 5: await process_frame
	_dump("LEGACY BASE STANCE")
	quit()
func _dump(tag):
	print("### ", tag)
	var BODY = b.get_node("BOXER/BODY")
	var body_local = BODY.global_position
	print("BODY global=", body_local, " rot=", rad_to_deg(BODY.rotation))
	for side in ["L","R"]:
		var fist = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side,side,side])
		var arm = b.get_node("BOXER/BODY/%s_ARM" % side)
		var d = fist.global_position - body_local
		print("  ", side, "_FIST body-local=", d, "  rel shoulder(mag,ang)= (", d.distance_to(arm.position), ", ", rad_to_deg(arm.position.angle_to_point(d)), ")")
	var head = b.get_node("BOXER/BODY/HEAD")
	print("  HEAD body-local=", head.global_position - body_local)
