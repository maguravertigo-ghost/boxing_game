extends SceneTree
## Проба: тренер с репликой в перерыве между раундами.
## Проверяем: реплика выводится, NPC виден, стоит в левом нижнем углу,
## гаснет при продолжении боя, и не дублируется.
## Запуск: godot --headless --path . -s tests/dbg_between.gd

var main: Node

func _initialize() -> void:
	main = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	for i in 200:
		await process_frame

	var gm = main.get_node("GAME_MANAGER")
	var mp = gm.MATCH_PROCESS
	mp.state = mp.S.MATCH_BEGIN
	for i in 120:
		await process_frame

	print("=== NPC до перерыва: visible=", gm.NPC_HUD_link.visible,
		" process=", gm.NPC_HUD_link.process_mode, " parent=", gm.NPC_HUD_link.get_parent().name)

	# насильно уводим матч в перерыв, не дожидаясь 60 секунд раунда
	mp.time_counter = 0
	for i in 10:
		await process_frame
	print("=== state после конца раунда: ", mp.S_keys[mp.state])

	if mp.state != mp.S.ROUND_BETWEEN:
		print("!!! не дошли до ROUND_BETWEEN, state=", mp.S_keys[mp.state])
	else:
		for i in 30: await process_frame
		var npc = gm.NPC_HUD_link
		print("=== В ПЕРЕРЫВЕ ===")
		print("  NPC visible = ", npc.visible, " (is_visible_in_tree = ", npc.is_visible_in_tree(), ")")
		print("  parent = ", npc.get_parent().name, " (ожидаем Marker_Trainer_L)")
		print("  trainer_state = ", npc.TS_keys[npc.trainer_state])
		print("  baloon_state = ", npc.BS_keys[npc.baloon_state])
		print("  Current_speech = ", npc.Current_speech)
		var texts := []
		for l in npc.STR_ARR:
			texts.append(l.text)
		print("  строки балуна = ", texts)

		# продолжаем бой
		mp.Hide_Between_Rounds_Trainer()
		mp.Continue_Match()
		for i in 10: await process_frame
		print("=== ПОСЛЕ ПРОДОЛЖЕНИЯ: state=", mp.S_keys[mp.state],
			" npc.visible=", gm.NPC_HUD_link.visible,
			" baloon=", gm.NPC_HUD_link.BS_keys[gm.NPC_HUD_link.baloon_state])
	quit()
