extends SceneTree
# Проверка гипотезы: ошибки "Rect2 size is negative" идут из поддерева зеркального Boxer_RIGHT
# (scale.x = -1). Если выпрямить масштаб - ошибок быть не должно.
func _initialize() -> void:
	var main: Node = load("res://SCENES/GAMEPLAY/main.tscn").instantiate()
	root.add_child(main)
	var br: Node2D = main.get_node("MATCH_MODE/Stage/AREA/Base_line/Boxer_RIGHT")
	print("Boxer_RIGHT.scale before = ", br.scale)
	br.scale.x = 1.0
	for i in 120:
		await process_frame
	print("=== кадры прошли (scale.x=1) ===")
	quit()
