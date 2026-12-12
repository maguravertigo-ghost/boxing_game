extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	await process_frame
	var arm: Node2D = b.get_node("BOXER/BODY/L_ARM")
	var fore: Node2D = b.get_node("BOXER/BODY/L_ARM/L_FOREARM")
	# кто пишет? выключаем ЛЕГАСИ
	for l in b.Limbs_ARR: l.set_process(false)
	b.L_ARM_Controller.to_base()
	for i in 5: await process_frame
	print("NEW only  : shoulder=", snapped(rad_to_deg(arm.rotation),0.01), " elbow=", snapped(rad_to_deg(fore.rotation),0.01))
	# включаем легаси обратно
	for l in b.Limbs_ARR: l.set_process(true)
	for i in 5: await process_frame
	print("BOTH      : shoulder=", snapped(rad_to_deg(arm.rotation),0.01), " elbow=", snapped(rad_to_deg(fore.rotation),0.01))
	# только легаси
	b.L_Arm_Marker.set_process(false)
	for i in 5: await process_frame
	print("LEGACY only: shoulder=", snapped(rad_to_deg(arm.rotation),0.01), " elbow=", snapped(rad_to_deg(fore.rotation),0.01))
	quit()
