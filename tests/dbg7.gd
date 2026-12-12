extends SceneTree
var b: Rigid_Boxer_class
var sm
func _initialize() -> void:
	# SLOW_MOTION stub (в реальной игре это узел сцены)
	sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new()
	sm.name = "SLOW_MOTION_STUB"
	root.add_child(sm)
	var packed: PackedScene = load("res://SCENES/BOXER/rigid_boxer.tscn")
	b = packed.instantiate()
	root.add_child(b)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new()
	f.Boxer_link = b
	f.exibition_mode = false
	f.name = "FLAGS_P1"
	b.add_child(f)
	b.FLAGS = f
	# заглушка HP_BAR, чтобы не сыпались ошибки на старте
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate()
	b.HP_BAR.name = "HP_BAR_stub"
	b.add_child(b.HP_BAR)
	for i in 3: await process_frame
	b.base_stance()
	for i in 3: await process_frame

	for punch in ["JAB","CROSS","UPPERCUT","BLOCK"]:
		print("### ", punch)
		b.FLAGS.set(punch, true)
		for i in 25: await process_frame
		b.FLAGS.set(punch, false)
		for i in 45: await process_frame
		print("  boxer_state=", b.S_keys[b.boxer_state], " ARM_L=", b.L_ARM_Controller.get_str_state(), " ARM_R=", b.R_ARM_Controller.get_str_state())
		print("  L hand: mag=", b.L_Arm_Marker.magnitude, " ang=", rad_to_deg(b.L_Arm_Marker.Vector_angle), " interp=", b.L_Arm_Marker.is_interpolating)
		print("  R hand: mag=", b.R_Arm_Marker.magnitude, " ang=", rad_to_deg(b.R_Arm_Marker.Vector_angle), " interp=", b.R_Arm_Marker.is_interpolating)
		print("  L shoulder rot=", rad_to_deg(b.get_node("BOXER/BODY/L_ARM").rotation), " fist global=", b.get_node("BOXER/BODY/L_ARM/L_FOREARM/L_FIST").global_position)
	quit()
