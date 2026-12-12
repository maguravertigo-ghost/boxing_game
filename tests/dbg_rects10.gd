extends SceneTree
func _initialize() -> void:
	print(">>> BEFORE instantiate")
	var ps: PackedScene = load("res://SCENES/GAMEPLAY/main.tscn")
	print(">>> BEFORE instantiate()")
	var main: Node = ps.instantiate()
	print(">>> AFTER instantiate() (not added)")
	for i in 5: await process_frame
	print(">>> BEFORE add_child")
	root.add_child(main)
	print(">>> AFTER add_child")
	for i in 30: await process_frame
	print(">>> done")
	quit()
