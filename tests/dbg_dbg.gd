extends SceneTree
func _initialize() -> void:
	var main = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	var gm = main.get_node("GAME_MANAGER")
	for i in 200: await process_frame
	gm.MATCH_PROCESS.state = gm.MATCH_PROCESS.S.MATCH_BEGIN
	for i in 120: await process_frame
	var bl = gm.Boxer_LEFT
	print("SLOW skip=", G.SLOW_MOTION.process_skip, " delay_state=", G.SLOW_MOTION.delay_state, " ", G.SLOW_MOTION.S.keys()[G.SLOW_MOTION.delay_state] if false else "")
	print("bl.process_mode=", bl.process_mode, " FLAGS=", bl.FLAGS, " FLAGS.BLOCK=", bl.FLAGS.BLOCK, " exibition=", bl.FLAGS.exibition_mode)
	print("bl.pos=", bl.position, " br.pos=", gm.Boxer_RIGHT.position)
	bl.FLAGS.CROSS = true
	for i in 30: await process_frame
	print("after cross: state=", bl.S_keys[bl.boxer_state], " L=", bl.L_ARM_Controller.get_str_state(), " pos=", bl.position)
	print("MATCH state=", gm.MATCH_PROCESS.S.keys()[gm.MATCH_PROCESS.state], " round=", gm.MATCH_PROCESS.round_state if "round_state" in gm.MATCH_PROCESS else "?")
	quit()
