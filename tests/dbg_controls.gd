extends SceneTree
## Проба: какие действия реально читает P1-флаги в матче.
## Запуск: godot --headless --path . -s tests/dbg_controls.gd
## Печатает: exibition_mode, набор действий в InputMap, и что происходит при "нажатии".

var main: Node

func _initialize() -> void:
	main = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	for i in 200:
		await process_frame

	var gm = main.get_node("GAME_MANAGER")
	gm.MATCH_PROCESS.state = gm.MATCH_PROCESS.S.MATCH_BEGIN
	for i in 120:
		await process_frame

	var bl = gm.Boxer_LEFT
	var br = gm.Boxer_RIGHT
	print("=== MATCH ===")
	print("BL.exibition_mode = ", bl.FLAGS.exibition_mode, " (true => P1 бросает удары сам, ввод игнорируется)")
	print("BL.FLAGS.CROSS/JAB/UPPERCUT/BLOCK = ", bl.FLAGS.CROSS, "/", bl.FLAGS.JAB, "/",
		bl.FLAGS.UPPERCUT, "/", bl.FLAGS.BLOCK)
	print("BR.exibition_mode = ", br.FLAGS.exibition_mode)
	print("BL.boxer_state = ", bl.S_keys[bl.boxer_state])

	print("=== ACTIONS в InputMap ===")
	for a in ["cross", "jab", "uppercut", "block", "ui_left", "ui_right", "ui_up", "ui_down",
			"W_action", "A_action", "S_action", "D_action"]:
		var has := InputMap.has_action(a)
		var keys := []
		if has:
			for e in InputMap.action_get_events(a):
				if e is InputEventKey:
					keys.append(OS.get_keycode_string(e.physical_keycode if e.physical_keycode != 0 else e.keycode))
		print("  ", a, ": action=", has, " keys=", keys)
	quit()
