extends SceneTree
func _initialize() -> void:
	var packed: PackedScene = load("res://SCENES/BOXER/rigid_boxer.tscn")
	var b: Rigid_Boxer_class = packed.instantiate()
	root.add_child(b)
	print("READY DONE")
	for m in b.L_ARM_Controller.target_Arm.get_children():
		print("child of IK marker: ", m.name, " type=", m.get_class())
	print("ik body_node=", b.L_ARM_Controller.target_Arm.body_node)
	print("max_len=", b.L_ARM_Controller.target_Arm.max_len)
	quit()
