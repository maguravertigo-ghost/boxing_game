extends SceneTree
# Проба машинки состояний: удар (cross/jab/uppercut) и блок.
var b: Rigid_Boxer_class
var f

func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name = "SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name = "HP"; b.add_child(b.HP_BAR)
	f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link = b; f.exibition_mode = false; f.name = "F"; b.add_child(f); b.FLAGS = f
	f.set_process(false)
	for i in 3: await process_frame

	print("== CROSS ==")
	f.CROSS = true
	await _watch(6)
	f.CROSS = false
	await _watch(200)
	print("  final: boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())

	print("== JAB ==")
	f.JAB = true
	await _watch(6)
	f.JAB = false
	await _watch(200)
	print("  final: boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())

	print("== UPPERCUT ==")
	f.UPPERCUT = true
	await _watch(6)
	f.UPPERCUT = false
	await _watch(260)
	print("  final: boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())

	print("== BLOCK hold ==")
	f.BLOCK = true
	await _watch(40)
	print("  held: boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())
	_report_fist()
	f.BLOCK = false
	await _watch(150)
	print("  released: boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())
	_report_fist()
	quit()

func _watch(frames: int) -> void:
	for i in frames:
		await process_frame
		if i % 4 == 0:
			print("   t=", i, " boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state(), " stam=", snappedf(b.Stamina, 0.001))

func _report_fist() -> void:
	for side in ["L", "R"]:
		var m = b.L_Arm_Marker if side == "L" else b.R_Arm_Marker
		print("    ", side, ": mag=", snappedf(m.magnitude, 0.01), " ang=", snappedf(rad_to_deg(m.Vector_angle), 0.1))
