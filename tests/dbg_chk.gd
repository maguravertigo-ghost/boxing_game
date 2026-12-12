extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 5: await process_frame
	b.L_ARM_Controller.set_process(false); b.R_ARM_Controller.set_process(false)
	print("scene windup=", b.L_ARM_Controller.vec_windup_uppercut, " release=", b.L_ARM_Controller.vec_release_uppercut)
	b.L_ARM_Controller.to_WINDUP_UPPERCUT(1000.0, 1.0)
	for i in 30: await process_frame
	print("marker L mag=", snappedf(b.L_Arm_Marker.magnitude,0.01), " ang=", snappedf(rad_to_deg(b.L_Arm_Marker.Vector_angle),0.1))
	b.L_Arm_Marker._reset_Marker(60.0, deg_to_rad(95.0))
	for i in 3: await process_frame
	print("reset  mag=", snappedf(b.L_Arm_Marker.magnitude,0.01), " ang=", snappedf(rad_to_deg(b.L_Arm_Marker.Vector_angle),0.1))
	quit()
