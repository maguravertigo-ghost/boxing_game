extends SceneTree
func _initialize() -> void:
	var main = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	var gm = main.get_node("GAME_MANAGER")
	for i in 200: await process_frame
	gm.MATCH_PROCESS.state = gm.MATCH_PROCESS.S.MATCH_BEGIN
	for i in 120: await process_frame
	var bl = gm.Boxer_LEFT
	var br = gm.Boxer_RIGHT
	bl.FLAGS.set_process(false)
	br.FLAGS.set_process(false)
	# принудительный KO правого~
	br.STUN_event()
	for i in 60: await process_frame
	print("after STUN: ", br.S_keys[br.boxer_state], " body=", br.BODY_Controller.get_str_state())
	br.Balance = 0.01
	br.Deal_Damage(1)
	for i in 40: await process_frame
	print("after Deal_Damage: ", br.S_keys[br.boxer_state], " ko=", br.HS_KNOCKOUT_keys[br.knockout_state], " body=", br.BODY_Controller.get_str_state(), " head=", br.HEAD_Controller.get_str_state())
	for i in 1200:
		await process_frame
		if i % 120 == 0:
			print("t=", i, " boxer=", br.S_keys[br.boxer_state], " ko=", br.HS_KNOCKOUT_keys[br.knockout_state],
				" L=", br.L_ARM_Controller.get_str_state(), " R=", br.R_ARM_Controller.get_str_state(),
				" body_rot=", snappedf(rad_to_deg(br.get_node("BOXER/BODY").rotation),0.1),
				" body_y=", snappedf(br.get_node("BOXER/BODY").position.y, 0.1),
				" ref=", gm.MATCH_PROCESS.REFEREE.visible if gm.MATCH_PROCESS.REFEREE else "?")
	quit()
