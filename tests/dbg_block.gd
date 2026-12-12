extends SceneTree
var b: Rigid_Boxer_class
var f
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 3: await process_frame
	for i in 60:
		b.FLAGS.BLOCK = true
		await process_frame
		if i % 2 == 0: print(i, " FLAGS.BLOCK=", b.FLAGS.BLOCK, " f.BLOCK=", f.BLOCK, " boxer=", b.S_keys[b.boxer_state], " BLOCK_is_enabled=", b.BLOCK_is_enabled, " delay=", b.Block_delay, " grounded=", b.PHYSICS.is_grounded)
	print("-- release --")
	for i in 60:
		b.FLAGS.BLOCK = false
		await process_frame
		if i % 6 == 0: print(i, " boxer=", b.S_keys[b.boxer_state], " L=", b.L_ARM_Controller.get_str_state(), " R=", b.R_ARM_Controller.get_str_state())
	quit()
