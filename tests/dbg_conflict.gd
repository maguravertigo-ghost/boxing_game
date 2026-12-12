extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	await process_frame
	var arm: Node2D = b.get_node("BOXER/BODY/L_ARM")
	print("Сколько writer-ов у L_ARM?")
	print("  legacy target_L_ARM есть: ", b.target_L_ARM != null, " process=", b.target_L_ARM.is_processing())
	print("  new    L_Arm_Marker есть: ", b.L_Arm_Marker != null, " process=", b.L_Arm_Marker.is_processing())
	print("Порядок _process (порядок в дереве):")
	arm.rotation = 0.0
	b.L_ARM_Controller.to_base()
	var after_new = rad_to_deg(arm.rotation)
	await process_frame
	var after_frame = rad_to_deg(arm.rotation)
	print("  после to_base(): ", after_new, "  после 1 кадра (обе системы): ", after_frame)
	# выключаем legacy
	for l in b.Limbs_ARR: l.set_process(false)
	b.L_ARM_Controller.to_base()
	await process_frame
	print("  только НОВАЯ система: ", rad_to_deg(arm.rotation))
	quit()
