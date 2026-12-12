extends SceneTree
func _initialize() -> void:
	var packed: PackedScene = load("res://SCENES/BOXER/rigid_boxer.tscn")
	var b: Rigid_Boxer_class = packed.instantiate()
	root.add_child(b)
	await process_frame
	var L_ARM = b.get_node("BOXER/BODY/L_ARM")
	var L_FORE = b.get_node("BOXER/BODY/L_ARM/L_FOREARM")
	print("== кто владеет L_ARM / L_FOREARM ==")
	print("L_ARM children: ", L_ARM.get_children().map(func(n): return n.name+":"+n.get_class()))
	# старые маркеры
	print("legacy target_L_ARM = ", b.target_L_ARM, " shoulder_node = ", b.target_L_ARM.shoulder.get_path())
	print("new  L_Arm_Marker     = ", b.L_Arm_Marker, " body_node = ", b.L_Arm_Marker.body_node.get_path())
	# смотрим, кто пишет rotation каждый кадр
	var r1 = L_ARM.rotation
	var f1 = L_FORE.rotation
	await process_frame
	print("legacy only? rot before=", rad_to_deg(r1), " after 1 frame=", rad_to_deg(L_ARM.rotation))
	# выключаем legacy и повторяем
	for legacy in [b.target_L_ARM, b.target_R_ARM, b.target_Head, b.target_Body, b.target_L_LEG, b.target_R_LEG]:
		legacy.set_process(false)
		legacy.visible = false
	b.L_ARM_Controller.to_base()
	print("--- после to_base() (новая система, legacy выключен) ---")
	print("L shoulder rot=", rad_to_deg(L_ARM.rotation), " elbow rot=", rad_to_deg(L_FORE.rotation))
	print("L_Arm_Marker pos=", b.L_Arm_Marker.position, " mag=", b.L_Arm_Marker.magnitude, " ang=", rad_to_deg(b.L_Arm_Marker.Vector_angle))
	var fist_global = b.get_node("BOXER/BODY/L_ARM/L_FOREARM/L_FIST").global_position
	print("FIST global=", fist_global, " (BODY global=", b.get_node("BOXER/BODY").global_position, ")")
	quit()
