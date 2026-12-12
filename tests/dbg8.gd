extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate()
	b.HP_BAR.name = "HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	for i in 3: await process_frame
	# отключаем старые маркеры
	for legacy in [b.target_L_ARM,b.target_R_ARM,b.target_Head,b.target_Body,b.target_L_LEG,b.target_R_LEG]:
		legacy.set_process(false)
	b.base_stance()
	for i in 5: await process_frame
	print("BASE  L fist=", _fist("L"), " R fist=", _fist("R"), " head=", b.get_node("BOXER/BODY/HEAD").global_position)
	b.L_ARM_Controller.to_SWING(0.12, 1.0); b.R_ARM_Controller.to_BLOCK(0.12, 1.0)
	for i in 30: await process_frame
	print("SWING L fist=", _fist("L"), " R fist=", _fist("R"), " Lstate=", b.L_ARM_Controller.get_str_state(), " Rstate=", b.R_ARM_Controller.get_str_state())
	for i in 80: await process_frame
	print("AFTER L fist=", _fist("L"), " R fist=", _fist("R"), " Lstate=", b.L_ARM_Controller.get_str_state(), " Rstate=", b.R_ARM_Controller.get_str_state())
	quit()
func _fist(side):
	return b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side,side,side]).global_position
