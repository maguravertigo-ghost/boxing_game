extends SceneTree
# Проба поз рук: каждая поза доводится до конца при выключенной машинке состояний.
var b: Rigid_Boxer_class

func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name = "SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name = "HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link = b; f.exibition_mode = false; f.name = "F"; b.add_child(f); b.FLAGS = f
	for i in 3: await process_frame
	# изолируем позы от машинки состояний~
	b.L_ARM_Controller.set_process(false)
	b.R_ARM_Controller.set_process(false)
	b.L_ARM_Controller.accuracy_MIN_angle = 0.0
	b.L_ARM_Controller.accuracy_MAX_angle = 0.0
	b.R_ARM_Controller.accuracy_MIN_angle = 0.0
	b.R_ARM_Controller.accuracy_MAX_angle = 0.0

	# ждём завершения всех интерполяций~
	await _settle()

	print("--- refer / expect ---")
	print("L base (12.13,-201.79) block (-9.34,-154.09) swing (48.13,-169.79) release (-6.80,-278.12) windup (147.68,-148.10) rel_up (-74.65,-172.87) stun (157.83,-165.35)")
	print("R base (-0.25,-187.57) block (-21.34,-169.53) swing (29.01,-165.28) release (-15.84,-301.92) windup (119.54,-179.00) rel_up (-97.44,-193.33) stun (154.73,-147.51)")

	await _pose("BASE", "to_base")
	await _pose("BLOCK", "to_BLOCK")
	await _pose("SWING", "to_SWING")
	await _pose("RELEASE", "to_RELEASE")
	await _pose("WINDUP", "to_WINDUP_UPPERCUT")
	await _pose("RADIAL", "to_RADIAL_UPPERCUT")
	await _pose("STUN", "to_STUN")
	quit()

func _pose(title: String, method: String) -> void:
	b.L_ARM_Controller.to_OFF()
	b.R_ARM_Controller.to_OFF()
	for c in [b.L_ARM_Controller, b.R_ARM_Controller]:
		if method == "to_base":
			c.to_base()
		elif method == "to_RADIAL_UPPERCUT":
			c.to_RADIAL_UPPERCUT(0.5, 1.0)
		else:
			c.call(method, 0.5, 1.0)
	await _settle()
	print("[", title, "]")
	_report()

func _settle() -> void:
	for i in 300:
		await process_frame
		if not b.L_Arm_Marker.is_interpolating and not b.R_Arm_Marker.is_interpolating:
			break
	for i in 2: await process_frame

func _report() -> void:
	for side in ["L", "R"]:
		var m = b.L_Arm_Marker if side == "L" else b.R_Arm_Marker
		var fist = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side, side, side])
		var local_fist = b.get_node("BOXER/BODY").to_local(fist.global_position)
		print("  ", side, ": mag=", snappedf(m.magnitude, 0.01), " ang=", snappedf(rad_to_deg(m.Vector_angle), 0.1),
			" fist_BODY=(", snappedf(local_fist.x, 0.01), ", ", snappedf(local_fist.y, 0.01), ")")
