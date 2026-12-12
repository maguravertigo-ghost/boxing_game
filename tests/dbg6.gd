extends SceneTree
var b: Rigid_Boxer_class
func _init_flags():
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new()
	f.Boxer_link = b
	f.exibition_mode = false
	f.name = "FLAGS_P1"
	b.add_child(f)
	b.FLAGS = f
	return f
func _initialize() -> void:
	var packed: PackedScene = load("res://SCENES/BOXER/rigid_boxer.tscn")
	b = packed.instantiate()
	root.add_child(b)
	_init_flags()
	for i in 3: await process_frame
	print("### base_stance")
	b.base_stance()
	for i in 3: await process_frame

	for punch in ["JAB","CROSS","UPPERCUT","BLOCK"]:
		print("### ", punch)
		b.set(punch if punch!="BLOCK" else "BLOCK", true) if false else null
		b.FLAGS.set(punch, true)
		for i in 60: await process_frame
		b.FLAGS.set(punch, false)
		for i in 40: await process_frame
		print("  boxer_state=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state(), " hands=", b.HS_keys[b.L_hand_state], "/", b.HS_keys[b.R_hand_state])

	print("### STUN_event")
	b.STUN_event()
	for i in 90: await process_frame
	print("  boxer_state=", b.S_keys[b.boxer_state], " body_state=", b.BODY_Controller.get_str_state())

	print("### _start_KNOCKOUT")
	b._start_KNOCKOUT()
	for i in 300: await process_frame
	print("  boxer_state=", b.S_keys[b.boxer_state], " ko=", b.HS_KNOCKOUT_keys[b.knockout_state])
	print("  BODY rot=", rad_to_deg(b.get_node("BOXER/BODY").rotation), " BODY pos=", b.get_node("BOXER/BODY").position)
	quit()
