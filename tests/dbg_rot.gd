extends SceneTree
# Проба: тело поворачивается -> руки/голова едут вместе, локальные позы сохраняются
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 3: await process_frame
	b.BODY_Controller.set_process(false)
	b.L_ARM_Controller.set_process(false); b.R_ARM_Controller.set_process(false)
	_rep("base")
	# поворот тела на 25 градусов~
	b.BODY_Controller.target_Body._reset_Marker(deg_to_rad(25.0))
	for i in 3: await process_frame
	_rep("body rot 25deg")
	# назад~
	b.BODY_Controller.target_Body._reset_Marker(0.0)
	for i in 3: await process_frame
	_rep("body rot 0")
	# перемещение всего тела в пространстве (физика)~
	b.position = Vector2(300, -40)
	for i in 3: await process_frame
	_rep("boxer moved")
	print("markers world: L=", b.L_Arm_Marker.global_position, " R=", b.R_Arm_Marker.global_position)
	# зеркальный боксёр~
	b.scale = Vector2(-1, 1)
	for i in 3: await process_frame
	_rep("mirrored")
	quit()

func _rep(tag: String) -> void:
	print("[", tag, "] body_rot=", snappedf(rad_to_deg(b.get_node("BOXER/BODY").rotation), 0.1))
	for side in ["L","R"]:
		var m = b.L_Arm_Marker if side=="L" else b.R_Arm_Marker
		var fist = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side,side,side])
		var loc = b.get_node("BOXER/BODY").to_local(fist.global_position)
		print("   ", side, " mag=", snappedf(m.magnitude,0.01), " ang=", snappedf(rad_to_deg(m.Vector_angle),0.1),
			" fist_BODY=(", snappedf(loc.x,0.01), ",", snappedf(loc.y,0.01), ")  fist_world=", fist.global_position)
