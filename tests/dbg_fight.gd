extends SceneTree
# Проба: настоящий бой - держим флаги и смотрим HP/позиции/сенсоры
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
	print("start dx=", snappedf(br.position.x - bl.position.x, 1.0))
	for i in 900:
		# оба бьют по кругу
		var phase = int(i / 45) % 3
		bl.FLAGS.CROSS = (phase == 0)
		bl.FLAGS.JAB = (phase == 1)
		bl.FLAGS.UPPERCUT = (phase == 2)
		br.FLAGS.CROSS = (phase == 1)
		br.FLAGS.JAB = (phase == 2)
		br.FLAGS.UPPERCUT = (phase == 0)
		await process_frame
		if i % 90 == 0:
			print("t=", i, " dx=", snappedf(br.position.x - bl.position.x, 1.0),
				" L[", bl.S_keys[bl.boxer_state], " hp=", snappedf(bl.HP_BAR.Real_HP, 0.001), " bal=", snappedf(bl.Balance, 0.01), " x=", snappedf(bl.position.x,1.0), "]",
				" R[", br.S_keys[br.boxer_state], " hp=", snappedf(br.HP_BAR.Real_HP, 0.001), " bal=", snappedf(br.Balance, 0.01), " x=", snappedf(br.position.x,1.0), "]")
	quit()
