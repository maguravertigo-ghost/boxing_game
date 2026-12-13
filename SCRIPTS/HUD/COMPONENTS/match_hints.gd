## Подсказка по клавишам в матче~ (низ экрана).
## Показывается только в MATCH_MODE и только пока не нажали "скрыть".
## F1 - редактор анимации, N - скрыть отладку, F3 - свернуть/развернуть подсказку.
class_name MATCH_HINTS_class
extends Control

const FONT_SIZE:int = 13

var label:Label
var is_collapsed:bool = false
var was_in_match:bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -26.0
	offset_bottom = 0.0
	offset_left = 0.0
	offset_right = 0.0

	# полупрозрачная подложка~
	var bg:ColorRect = ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.06, 0.62)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	label = Label.new()
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", Color(0.82, 0.94, 1.0))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)

	hide_all()

func _process(_delta:float) -> void:
	# подсказка живёт только в матче~
	var in_match:bool = false
	if G.GAME_MANAGER != null and G.GAME_MANAGER.MATCH_MODE != null:
		in_match = G.GAME_MANAGER.MATCH_MODE.visible
	if in_match != was_in_match:
		was_in_match = in_match
		if in_match:
			visible = true
		else:
			hide_all()

	if not visible:
		return
	label.text = build_text()

func build_text() -> String:
	if is_collapsed:
		return "[F3] подсказка"
	return "F1 — редактор анимации   ·   N — скрыть отладку   ·   F3 — скрыть подсказку   ·   " + \
		"↑/↓/←/→ — блок/джэб/кросс/апперкот   ·   H — пауза"

func _input(event:InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F3:
		is_collapsed = !is_collapsed
		get_viewport().set_input_as_handled()

func hide_all() -> void:
	visible = false
