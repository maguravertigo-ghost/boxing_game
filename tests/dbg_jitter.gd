extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 3: await process_frame
	b.L_ARM_Controller.set_process(false)
	# фиксируем руку в позиции release, потом jitter
	b.L_ARM_Controller.to_RELEASE(100.0, 1.0)
	for i in 300:
		await process_frame
		if not b.L_Arm_Marker.is_interpolating: break
	var fore = b.get_node("BOXER/BODY/L_ARM/L_FOREARM")
	print("release elbow deg=", snappedf(rad_to_deg(fore.rotation),0.01))
	b.L_ARM_Controller.to_JITTER(0.5)
	var prev = 999.0
	for i in 40:
		await process_frame
		var e = rad_to_deg(fore.rotation)
		print(i, " elbow=", snappedf(e,0.02), " d=", snappedf(e-prev,0.02), " interp=", b.L_Arm_Marker.is_interpolating if b.L_Arm_Marker else "-")
		prev = e
	quit()
