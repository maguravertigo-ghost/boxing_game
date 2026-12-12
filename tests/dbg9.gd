extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	for i in 2: await process_frame
	# полностью изолируем новую систему
	for legacy in [b.target_L_ARM,b.target_R_ARM,b.target_Head,b.target_Body,b.target_L_LEG,b.target_R_LEG]:
		legacy.set_process(false)
	print("--- scene values ---")
	print("L vec_base=", b.L_ARM_Controller.vec_base, " R vec_base=", b.R_ARM_Controller.vec_base)
	print("L vec_block=", b.L_ARM_Controller.vec_block, " R vec_block=", b.R_ARM_Controller.vec_block)
	print("--- to_base() ---")
	b.L_ARM_Controller.to_base(); b.R_ARM_Controller.to_base()
	for i in 3: await process_frame
	for side in ["L","R"]:
		var m = b.L_Arm_Marker if side=="L" else b.R_Arm_Marker
		var arm = b.get_node("BOXER/BODY/%s_ARM" % side)
		var fore = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM" % [side,side])
		var fist = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side,side,side])
		var head = b.get_node("BOXER/BODY/HEAD")
		print(side, ": marker mag=", snapped(m.magnitude,0.01), " ang=", snapped(rad_to_deg(m.Vector_angle),0.1),
			" | shoulder rot=", snapped(rad_to_deg(arm.rotation),0.1), " elbow=", snapped(rad_to_deg(fore.rotation),0.1),
			" | fist=", fist.global_position, " head=", head.global_position, " flip=", m.flip_elbow)
	quit()
