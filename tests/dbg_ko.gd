extends SceneTree
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate()
	root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	for i in 3: await process_frame
	print("### вызываем _start_KNOCKOUT()")
	b._start_KNOCKOUT()
	for i in 120: await process_frame
	print("  after: boxer_state=", b.S_keys[b.boxer_state], " knockout_state=", b.HS_KNOCKOUT_keys[b.knockout_state])
	print("  BODY rot=", rad_to_deg(b.get_node("BOXER/BODY").rotation), " body_state=", b.BODY_Controller.get_str_state())
	quit()
