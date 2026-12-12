extends SceneTree
func _initialize() -> void:
	var packed: PackedScene = load("res://SCENES/BOXER/rigid_boxer.tscn")
	var b: Rigid_Boxer_class = packed.instantiate()
	root.add_child(b)
	await process_frame
	var mk = b.get_node("BOXER/BODY/L_Arm_Marker")
	print("frame1: ArmL=", mk.Length_Shoulder, " ForeL=", mk.Length_Forearm, " max=", mk.max_len, " flip=", mk.flip_elbow)
	print("  forearm global=", mk.Forearm_node.global_position, " fist global=", mk.Fist_node.global_position)
	print("  body_node global=", mk.body_node.global_position)
	await process_frame
	print("frame2: ArmL=", mk.Length_Shoulder, " max=", mk.max_len)
	quit()
