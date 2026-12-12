extends SceneTree
# Проба апперкота: вращение в плече с зафиксированным локтём ДОЛЖНО попадать в подбородок.
# Меряем две вещи:
#   1) угол локтя (угол между плечом и предплечьем) в фазе замаха и проворота
#   2) траекторию кулака: дуга, а не прямая (рывок = большое смещение за кадр)

var b: Rigid_Boxer_class

func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name = "SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name = "HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link = b; f.exibition_mode = false; f.name = "F"; b.add_child(f); b.FLAGS = f
	for i in 3: await process_frame
	f.set_process(false)

	# изолируем руку от машинки состояний - ведём фазы вручную~
	b.L_ARM_Controller.set_process(false)
	b.R_ARM_Controller.set_process(false)
	b.L_ARM_Controller.accuracy_MIN_angle = 0.0
	b.L_ARM_Controller.accuracy_MAX_angle = 0.0
	await _settle()

	var m: Drag_Arm_IK_EX_class = b.L_Arm_Marker
	print("flip_elbow=", m.flip_elbow, " shoulder=", snapped(m.Length_Shoulder, 0.1), " forearm=", snapped(m.Length_Forearm, 0.1))

	var target_elbow:float = rad_to_deg(b.L_ARM_Controller.uppercut_elbow_angle)

	# --- фаза I: замах апперкота (кулак опускается) ---
	b.L_ARM_Controller.to_WINDUP_UPPERCUT(b.uppercut_swing_anim_speed, 1.0)
	await _trace("windup")
	var elbow_1:float = _elbow_deg(m)
	print("  WINDUP: elbow=", snapped(elbow_1, 0.1), "° (target ", snapped(target_elbow, 0.1), "°)"
		, " fist_angle=", snapped(rad_to_deg(m.Vector_angle), 0.1))

	# --- фаза II: проворот в плече ---
	b.L_ARM_Controller.to_RADIAL_UPPERCUT(b.uppercut_release_anim_speed, 1.0)
	await _trace("radial")
	var elbow_2:float = _elbow_deg(m)
	print("  RADIAL: elbow=", snapped(elbow_2, 0.1), "° fist_angle=", snapped(rad_to_deg(m.Vector_angle), 0.1))

	# итог~
	var fist := m.Fist_node.global_position - b.get_node("BOXER/BODY").global_position
	print("RESULT fist_local=", fist, " mag=", snapped(fist.length(), 0.1),
		" angle_deg=", snapped(rad_to_deg(fist.angle()), 0.1),
		" elbow_kept=", snapped(elbow_2, 0.1), "°")
	var ok:bool = absf(elbow_2 - target_elbow) < 4.0 and absf(elbow_1 - target_elbow) < 4.0
	print("OK: локоть держится " if ok else "FAIL: локоть не держится - апперкот снова 'выброс руки' ")
	quit()

# угол между плечом и предплечьем, градусы~
func _elbow_deg(m: Drag_Arm_IK_EX_class) -> float:
	var a: Vector2 = m.Fist_node.global_position - m.Forearm_node.global_position
	var c: Vector2 = m.body_node.global_position - m.Forearm_node.global_position
	return rad_to_deg(a.angle_to(c))

func _settle() -> void:
	for i in 90:
		await process_frame
		if not b.L_Arm_Marker.is_interpolating:
			return

# покадровая трассировка кулака: смещение за кадр (ищем рывки)
func _trace(param_tag: String) -> void:
	var prev: Vector2 = b.L_Arm_Marker.Fist_node.global_position
	var max_step: float = 0.0
	var steps: Array = []
	for i in 120:
		await process_frame
		var now: Vector2 = b.L_Arm_Marker.Fist_node.global_position
		var step: float = now.distance_to(prev)
		max_step = maxf(max_step, step)
		steps.append(snapped(step, 0.01))
		prev = now
		if not b.L_Arm_Marker.is_interpolating:
			break
	print(param_tag, ": frames=", steps.size(), " max_step=", snapped(max_step, 0.01), " steps=", steps)
