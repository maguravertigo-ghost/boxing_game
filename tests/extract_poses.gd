extends SceneTree
var b: Rigid_Boxer_class

const POSES := {
	"L": {
		"base":            Vector2(128.781, -280.857),
		"block":           Vector2(81.08588, -302.3246),
		"swing":           Vector2(96.78101, -244.857),
		"release":         Vector2(208.0859, -300.3246),
		"windup_uppercut": Vector2(75.08588, -145.3246),
		"release_upper":   Vector2(99.87361, -367.6294),
		"stun":            Vector2(92.33163, -135.1758),
	},
	"R": {
		"base":            Vector2(67.781, -267.857),
		"block":           Vector2(49.5825, -288.6549),
		"swing":           Vector2(45.781, -238.857),
		"release":         Vector2(212.781, -284.857),
		"windup_uppercut": Vector2(60.33418, -148.4052),
		"release_upper":   Vector2(73.33418, -364.4052),
		"stun":            Vector2(29.19796, -112.9955),
	},
}

func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	await process_frame
	# только старые маркеры
	for m in b.Markers_ARR: m.set_process(false)
	for leg in b.Limbs_ARR: leg.set_process(false)
	var BODY: Node2D = b.get_node("BOXER/BODY")
	print("BODY local pos=", BODY.position, " root=", b.global_position)
	for side in ["L","R"]:
		var marker = b.target_L_ARM if side=="L" else b.target_R_ARM
		var arm: Node2D = b.get_node("BOXER/BODY/%s_ARM" % side)
		var fist: Node2D = b.get_node("BOXER/BODY/%s_ARM/%s_FOREARM/%s_FIST" % [side,side,side])
		print("### side ", side, " shoulder(BODY-local)=", arm.position)
		for pose_name in POSES[side]:
			marker.position = POSES[side][pose_name]
			marker._apply_constraints()
			marker._move_target()
			var fist_local: Vector2 = BODY.to_local(fist.global_position)
			var rel: Vector2 = fist_local - arm.position
			print('  "%s": Vector2(%.2f, %.5f),  # mag=%.1f ang=%.1f deg   fist=%s' % [
				pose_name, rel.length(), rel.angle(), rel.length(), rad_to_deg(rel.angle()), rel])
	quit()
