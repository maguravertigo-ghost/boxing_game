extends SceneTree
# Проба поз рук в новой системе: сравнение с эталонной таблицей.
var b: Rigid_Boxer_class

func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name = "SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name = "HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link = b; f.exibition_mode = false; f.name = "F"; b.add_child(f); b.FLAGS = f
	for i in 3: await process_frame
	print("=== BASE ===")
	_report()
	print("=== BLOCK ===")
	b.L_ARM_Controller.to_BLOCK(1.0, 1.0); b.R_ARM_Controller.to_BLOCK(1.0, 1.0)
	for i in 200: await process_frame
	_report()
	print("=== SWING ===")
	b.L_ARM_Controller.to_SWING(1.0, 1.0); b.R_ARM_Controller.to_SWING(1.0, 1.0)
	for i in 200: await process_frame
	_report()
	print("=== WINDUP UPPERCUT ===")
	b.L_ARM_Controller.to_WINDUP_UPPERCUT(1.0, 1.0); b.R_ARM_Controller.to_WINDUP_UPPERCUT(1.0, 1.0)
	for i in 200: await process_frame
	_report()
	print("=== RADIAL (release uppercut) ===")
	b.L_ARM_Controller.to_RADIAL_UPPERCUT(0.02, 1.0); b.R_ARM_Controller.to_RADIAL_UPPERCUT(0.02, 1.0)
	for i in 200: await process_frame
	_report()
	print("=== back to base ===")
	b.L_ARM_Controller.to_base(); b.R_ARM_Controller.to_base()
	for i in 3: await process_frame
	_report()
	quit()

func _report() -> void:
	for side in ["L", "R"]:
		var m = b.L_Arm_Marker if side == "L" else b.R_Arm_Marker
		var fore = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM" % [side, side])
		var fist = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side, side, side])
		var local_fist = b.get_node("BOXER/BODY").to_local(fist.global_position)
		print(side, ": mag=", snappedf(m.magnitude, 0.01), " ang=", snappedf(rad_to_deg(m.Vector_angle), 0.1),
			" | elbow=", snappedf(rad_to_deg(fore.rotation), 0.1),
			" | fist_BODY=", Vector2(snappedf(local_fist.x, 0.01), snappedf(local_fist.y, 0.01)),
			" | interp=", m.is_interpolating)
