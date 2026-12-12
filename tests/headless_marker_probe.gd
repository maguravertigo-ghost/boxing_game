## Headless-проба маркеров боксёра (без окон/рендера)
## Запуск:
##   godot --headless --path . -s tests/headless_marker_probe.gd
## Что делает:
##   1. инстансит rigid_boxer.tscn
##   2. делает base_stance()
##   3. прогоняет пару кадров и печатает фактическое состояние маркеров/IK
extends SceneTree

const BOXER_SRC := "res://SCENES/BOXER/rigid_boxer.tscn"

func _initialize() -> void:
	var packed: PackedScene = load(BOXER_SRC)
	var boxer: Rigid_Boxer_class = packed.instantiate()
	root.add_child(boxer)
	_dump("AFTER_INSTANTIATE", boxer)
	boxer.base_stance()
	_dump("AFTER_BASE_STANCE", boxer)
	_run_idle_frames(boxer, 10)
	_dump("AFTER_10_IDLE_FRAMES", boxer)
	quit()

func _run_idle_frames(boxer: Rigid_Boxer_class, frames: int) -> void:
	for i in frames:
		boxer._process(1.0 / 60.0)

func _dump(tag: String, boxer: Rigid_Boxer_class) -> void:
	print("---- ", tag, " ----")
	print("boxer.position = ", boxer.position)
	print("BODY.rotation = ", rad_to_deg(boxer.BODY_Controller.target_Body.body_node.rotation))
	print("HEAD.rotation = ", rad_to_deg(boxer.HEAD_Controller.target_Head.body_node.rotation))
	_arm("L_ARM", boxer.L_ARM_Controller.target_Arm, boxer.target_L_ARM)
	_arm("R_ARM", boxer.R_ARM_Controller.target_Arm, boxer.target_R_ARM)
	print("L_LEG.rotation = ", rad_to_deg(boxer.L_Leg_Marker.body_node.rotation))
	print("R_LEG.rotation = ", rad_to_deg(boxer.R_Leg_Marker.body_node.rotation))

func _arm(tag: String, ik: Drag_Arm_IK_EX_class, old_marker: Drag_Arm_class) -> void:
	print(tag, ":")
	print("   IK marker pos = ", ik.position, " mag = ", ik.magnitude, " ang(deg) = ", rad_to_deg(ik.Vector_angle))
	print("   IK max_len = ", ik.max_len, " shoulder = ", ik.Length_Shoulder, " forearm = ", ik.Length_Forearm)
	print("   shoulder rot(deg) = ", rad_to_deg(ik.body_node.rotation), " elbow rot(deg) = ", rad_to_deg(ik.Forearm_node.rotation))
	print("   OLD target position = ", old_marker.position, " (legacy Drag_Arm_class)")
