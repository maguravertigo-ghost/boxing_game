extends SceneTree
func _initialize() -> void:
	var packed: PackedScene = load("res://SCENES/BOXER/rigid_boxer.tscn")
	var b: Rigid_Boxer_class = packed.instantiate()
	root.add_child(b)
	await process_frame
	var L = b.get_node("BOXER/BODY/L_Arm_Marker")
	var R = b.get_node("BOXER/BODY/R_Arm_Marker")
	for i in 40:
		await process_frame
	print("L: shoulder rot=", rad_to_deg(L.body_node.rotation), " fore rot=", rad_to_deg(L.Forearm_node.rotation))
	print("L: marker pos=", L.position, " body_node pos=", L.body_node.position, " fist global=", L.Fist_node.global_position)
	print("R: shoulder rot=", rad_to_deg(R.body_node.rotation), " fore rot=", rad_to_deg(R.Forearm_node.rotation))
	print("R: marker pos=", R.position, " body_node pos=", R.body_node.position, " fist global=", R.Fist_node.global_position)
	print("--- state machines ---")
	print("L_ARM_Controller.arm_state=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())
	print("boxer_state=", b.S_keys[b.boxer_state], " body_state=", b.BODY_Controller.get_str_state(), " head_state=", b.HEAD_Controller.get_str_state())
	print("head rot=", rad_to_deg(b.HEAD_Controller.target_Head.body_node.rotation))
	quit()
