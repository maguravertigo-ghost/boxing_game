extends SceneTree
# Проба: живой матч - следим, что боксёры реально дерутся и не застревают
func _initialize() -> void:
	var main = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	var gm = main.get_node("GAME_MANAGER")
	for i in 200: await process_frame
	gm.MATCH_PROCESS.state = gm.MATCH_PROCESS.S.MATCH_BEGIN
	var seen := {}
	for i in 1500:
		await process_frame
		if i % 60 != 0: continue
		var bl = gm.Boxer_LEFT
		var br = gm.Boxer_RIGHT
		if bl == null or br == null: continue
		print("t=", i, " L[boxer=", bl.S_keys[bl.boxer_state], " L=", bl.L_ARM_Controller.get_str_state(), " R=", bl.R_ARM_Controller.get_str_state(), " hp=", snappedf(bl.HP_BAR.Real_HP, 0.01), "]  R[boxer=", br.S_keys[br.boxer_state], " L=", br.L_ARM_Controller.get_str_state(), " R=", br.R_ARM_Controller.get_str_state(), " hp=", snappedf(br.HP_BAR.Real_HP, 0.01), "]")
	quit()
