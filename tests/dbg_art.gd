extends SceneTree
# Проба: связь позы с графикой (где кулак относительно головы/тела в мировых координатах)
var b: Rigid_Boxer_class
func _initialize() -> void:
	var sm = load("res://SCRIPTS/GAMEPLAY/slow_motion.gd").new(); sm.name="SM"; root.add_child(sm)
	b = load("res://SCENES/BOXER/rigid_boxer.tscn").instantiate(); root.add_child(b)
	b.HP_BAR = load("res://SCENES/HUD/RING_EVENT/hp_bar.tscn").instantiate(); b.HP_BAR.name="HP"; b.add_child(b.HP_BAR)
	var f = load("res://SCRIPTS/GAMEPLAY/flags_p1.gd").new(); f.Boxer_link=b; f.exibition_mode=false; f.name="F"; b.add_child(f); b.FLAGS=f
	f.set_process(false)
	for i in 3: await process_frame
	print("boxer pos=", b.position, " BODY local=", b.get_node("BOXER/BODY").position)
	_spr("head", b.get_node("BOXER/BODY/HEAD/Head_spr"))
	_spr("body", b.get_node("BOXER/BODY/Body_spr (*SH)"))
	_spr("L_glove", b.get_node("BOXER/BODY/L_ARM/L_FOREARM/L_forearm_sprite2d (*SH)/L_Gloves_overlay"))
	_spr("R_glove", b.get_node("BOXER/BODY/R_ARM/R_FOREARM/R_forearm_sprite2d (*SH)/R_Gloves_overlay"))
	_spr("L_shoulder", b.get_node("BOXER/BODY/L_ARM/L_shoulder_sprite2d (*SH)"))
	_spr("L_forearm", b.get_node("BOXER/BODY/L_ARM/L_FOREARM/L_forearm_sprite2d (*SH)"))
	print("--- sensors ---")
	print("Sensor_HEAD pos=", b.get_node("BOXER/BODY/HEAD/Area_HEAD2").global_position)
	print("Sensor_L_ARM(fist) pos=", b.get_node("BOXER/BODY/L_ARM/L_FOREARM/L_FIST/Area_L_ARM").global_position)
	quit()

func _spr(tag: String, s: Sprite2D) -> void:
	var tex_size = s.texture.get_size() if s.texture else Vector2.ZERO
	var rect = s.get_global_transform() * Rect2(-tex_size * 0.5 + s.offset, tex_size)
	print(tag, ": center=", s.global_position, " rect=", rect, " rot_deg=", snappedf(rad_to_deg(s.global_rotation),0.1))
