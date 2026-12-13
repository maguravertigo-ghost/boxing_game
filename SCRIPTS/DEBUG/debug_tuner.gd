## ANIMATION EDITOR~ - редактор поз и таймингов боя.
##
## ДВА РЕЖИМА (~LIVE~ / ~EDITOR~), переключение - кнопка вверху окна:
##   LIVE   - как в игре: бьём, защищаемся, смотрим попадания и рывки.
##   EDITOR - тело боксёра замирает, маркеры можно ТАЩИТЬ МЫШЬЮ и выставлять позу.
##            Поза запоминается в текущий "кадр" (левая/правая рука отдельно).
##
## Для каждой РУКИ кадры:  стойка, блок, замах прямого, выброс прямого,
##                         замах апперкота, выброс апперкота.
## Для всего БОКСЁРА:      стойка, блок, кросс, джэб, левый апперкот, правый апперкот
##                         (собираются из кадров рук + ноги/корпус).
##
## УГЛЫ ПОКАЗЫВАЮТСЯ В ГРАДУСАХ (-180..180), внутри хранятся радианы.
## Клавиши:  T или F1 - открыть/закрыть,  L - режим,  C - скопировать позу,
##           Enter - применить кадр к боксёру,  R - сброс маркеров.
class_name DEBUG_TUNER_class
extends CanvasLayer

const WIDTH:float = 620.0
const ROW_H:float = 24.0
const FONT_SIZE:int = 13

# === кадры рук: (magnitude, angle_rad) ===
const ARM_FRAMES:Array = [
	["base", "стойка"], ["block", "блок"], ["swing", "замах прямого"],
	["release", "выброс прямого"], ["windup_up", "замах апперкота"],
	["release_up", "выброс апперкота"],
]
# === кадры всего боксёра: (левая рука, правая рука, ноги/корпус) ===
const BODY_FRAMES:Array = [
	["base", "стойка", "base", "base"],
	["block", "блок", "block", "block"],
	["cross", "кросс", "swing", "block"],
	["jab", "джэб", "block", "swing"],
	["up_L", "апперкот левый", "windup_up", "block"],
	["up_R", "апперкот правый", "block", "windup_up"],
]

var boxer:Rigid_Boxer_class

var panel:Panel
var title:Label
var mode_label:Label
var status_label:Label
var vbox:VBoxContainer
var scroll:ScrollContainer
var drag_bar:HBoxContainer
var rec_bar:HBoxContainer
var arm_rows_ARR:Array = []
var body_rows_ARR:Array = []

var is_open:bool = false
var editor_mode:bool = false # false = LIVE, true = EDITOR
var arm_focus:int = 0 # 0 = LEFT, 1 = RIGHT

# === хранение кадров: [arm_side][frame_name] = Vector3(magnitude, angle_rad, elbow_rad) ===
var frames:Dictionary = {}

func _ready() -> void:
	G.TUNER = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 120
	build_frame()
	hide_ui()

# ========================================================== каркас окна
func build_frame() -> void:
	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(0, 0)
	panel.size = Vector2(WIDTH, 700)
	var style:StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.10, 0.95)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.25, 0.75, 0.55, 1.0)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP # окно забирает мышь~
	add_child(panel)

	title = Label.new()
	title.text = "РЕДАКТОР АНИМАЦИИ"
	title.position = Vector2(12, 6)
	title.add_theme_color_override("font_color", Color(0.5, 1.0, 0.8))
	title.add_theme_font_size_override("font_size", 17)
	panel.add_child(title)

	# === РЕЖИМ: LIVE / EDITOR ===
	var mode_btn:Button = Button.new()
	mode_btn.name = "Mode_bttn"
	mode_btn.position = Vector2(WIDTH - 250, 6)
	mode_btn.size = Vector2(110, 26)
	mode_btn.add_theme_font_size_override("font_size", 12)
	mode_btn.pressed.connect(toggle_mode)
	panel.add_child(mode_btn)

	mode_label = Label.new()
	mode_label.position = Vector2(WIDTH - 134, 10)
	mode_label.add_theme_font_size_override("font_size", 13)
	panel.add_child(mode_label)

	status_label = Label.new()
	status_label.position = Vector2(12, 30)
	status_label.add_theme_font_size_override("font_size", 11)
	status_label.add_theme_color_override("font_color", Color(0.65, 0.72, 0.8))
	panel.add_child(status_label)

	# === живой замер попадания (LIVE) ===
	hit_label = Label.new()
	hit_label.position = Vector2(12, 50)
	hit_label.add_theme_font_size_override("font_size", 12)
	hit_label.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	panel.add_child(hit_label)

	# === кнопки живого боя ===
	drag_bar = HBoxContainer.new()
	drag_bar.position = Vector2(8, 92)
	panel.add_child(drag_bar)
	for pair in [["CROSS", "_btn_cross"], ["JAB", "_btn_jab"], ["UP L", "_btn_upper_l"],
			["UP R", "_btn_upper_r"], ["BLOCK", "_btn_block"], ["KO", "_btn_ko"]]:
		var b:Button = Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(84, 24)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(Callable(self, pair[1]))
		drag_bar.add_child(b)

	# === запись ===
	rec_bar = HBoxContainer.new()
	rec_bar.position = Vector2(8, 120)
	panel.add_child(rec_bar)
	for pair in [["● REC", "_btn_rec"], ["РЫВКИ", "_btn_jerks"], ["СОХРАНИТЬ", "_btn_save"]]:
		var b:Button = Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(104, 24)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(Callable(self, pair[1]))
		rec_bar.add_child(b)
	rec_status = Label.new()
	rec_status.add_theme_font_size_override("font_size", 11)
	rec_status.add_theme_color_override("font_color", Color(0.6, 0.9, 0.7))
	rec_bar.add_child(rec_status)

	# === список кадров ===
	scroll = ScrollContainer.new()
	scroll.position = Vector2(8, 152)
	scroll.size = Vector2(WIDTH - 16, 540)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_FILL
	scroll.add_child(vbox)

var hit_label:Label
var rec_status:Label

# ========================================================== режимы
func toggle_mode() -> void:
	set_mode(!editor_mode)

func set_mode(param_editor:bool) -> void:
	editor_mode = param_editor
	update_mode_label()
	Drag_Marker_EX_class.editor_drag_enabled = editor_mode
	if editor_mode:
		freeze_body()
	else:
		unfreeze_body()
	rebuild_frames()

func update_mode_label() -> void:
	var btn:Button = panel.get_node_or_null("Mode_bttn")
	if btn != null:
		btn.text = "РЕЖИМ: EDITOR" if editor_mode else "РЕЖИМ: LIVE"
	mode_label.text = "тащим маркеры: %s" % ("ДА - тяни за кружки" if editor_mode else "нет (бой)")
	mode_label.add_theme_color_override("font_color",
		Color(1.0, 0.85, 0.4) if editor_mode else Color(0.5, 0.9, 0.6))

## Заморозить боксёра~ - машинки состояний выключены, маркеры активны
func freeze_body() -> void:
	if boxer == null:
		return
	boxer.boxer_state = Rigid_Boxer_class.S.OFF
	boxer.L_ARM_Controller.set_process(false)
	boxer.R_ARM_Controller.set_process(false)
	boxer.HEAD_Controller.set_process(false)
	boxer.BODY_Controller.set_process(false)
	for m:Drag_Marker_EX_class in boxer.Markers_ARR:
		if m != null:
			m.is_interpolating = false
			m.is_active = true
			m.visible = true
			m.debug_draw = true
	# руки: маркер ведёт мышь, IK не спорит с ней~
	boxer.L_Arm_Marker.editor_pose_mode = true
	boxer.R_Arm_Marker.editor_pose_mode = true

## Вернуть боксёра в бой~
func unfreeze_body() -> void:
	if boxer == null:
		return
	boxer.L_ARM_Controller.set_process(true)
	boxer.R_ARM_Controller.set_process(true)
	boxer.HEAD_Controller.set_process(true)
	boxer.BODY_Controller.set_process(true)
	boxer.boxer_state = Rigid_Boxer_class.S.MAIN
	Drag_Marker_EX_class.Marker_in_selection = null
	boxer.L_Arm_Marker.editor_pose_mode = false
	boxer.R_Arm_Marker.editor_pose_mode = false

# ========================================================== привязка
func bind_boxer(param_boxer:Rigid_Boxer_class) -> void:
	boxer = param_boxer
	if boxer == null:
		return
	read_current_frames()
	rebuild_frames()

## Считать ТЕКУЩИЕ позы в кадры, чтобы редактор стартовал с живого состояния~
func read_current_frames() -> void:
	if boxer == null:
		return
	frames.clear()
	frames[0] = read_arm_frames(boxer.L_ARM_Controller, boxer.L_Arm_Marker)
	frames[1] = read_arm_frames(boxer.R_ARM_Controller, boxer.R_Arm_Marker)

func read_arm_frames(param_ctrl:ARM_Controller_class, param_marker:Drag_Arm_IK_EX_class) -> Dictionary:
	return {
		"base": Vector3(param_ctrl.vec_base.x, param_ctrl.vec_base.y, param_ctrl.uppercut_elbow_angle),
		"block": Vector3(param_ctrl.vec_block.x, param_ctrl.vec_block.y, param_ctrl.uppercut_elbow_angle),
		"swing": Vector3(param_ctrl.vec_swing.x, param_ctrl.vec_swing.y, param_ctrl.uppercut_elbow_angle),
		"release": Vector3(param_ctrl.vec_release.x, param_ctrl.vec_release.y, param_ctrl.uppercut_elbow_angle),
		"windup_up": Vector3(param_ctrl.vec_windup_uppercut.x, param_ctrl.vec_windup_uppercut.y, param_ctrl.uppercut_elbow_angle),
		"release_up": Vector3(param_ctrl.vec_release_uppercut.x, param_ctrl.vec_release_uppercut.y, param_ctrl.uppercut_elbow_angle),
	}

func get_marker(param_side:int) -> Drag_Arm_IK_EX_class:
	if boxer == null:
		return null
	return boxer.L_Arm_Marker if param_side == 0 else boxer.R_Arm_Marker

func get_ctrl(param_side:int) -> ARM_Controller_class:
	if boxer == null:
		return null
	return boxer.L_ARM_Controller if param_side == 0 else boxer.R_ARM_Controller

# ========================================================== кадры
## Захватить позу с живого маркера в кадр~
func capture_frame(param_side:int, param_frame:String) -> void:
	var m:Drag_Arm_IK_EX_class = get_marker(param_side)
	var c:ARM_Controller_class = get_ctrl(param_side)
	if m == null or c == null:
		return
	if frames.get(param_side) == null:
		frames[param_side] = {}
	var elbow:float = c.uppercut_elbow_angle
	if m._rotary_fixed_elbow:
		elbow = m._rotary_elbow_angle
	frames[param_side][param_frame] = Vector3(m.magnitude, wrapf(m.Vector_angle, -PI, PI), elbow)
	status_label.text = "кадр [%s] захвачен: mag=%.1f  угол=%.1f°  локоть=%.0f°" % [
		param_frame, m.magnitude, m.get_angle_deg(), rad_to_deg(elbow)]
	rebuild_frames()

## Применить кадр к боксёру~
func apply_frame(param_side:int, param_frame:String) -> void:
	var m:Drag_Arm_IK_EX_class = get_marker(param_side)
	var c:ARM_Controller_class = get_ctrl(param_side)
	if m == null or c == null:
		return
	var v:Vector3 = get_frame(param_side, param_frame)
	m.is_interpolating = false
	m._rotary_fixed_elbow = false
	m._reset_Marker(v.x, v.y)
	c.uppercut_elbow_angle = v.z
	status_label.text = "применён [%s]: mag=%.1f  угол=%.1f°" % [param_frame, v.x, rad_to_deg(v.y)]

func get_frame(param_side:int, param_frame:String) -> Vector3:
	if frames.get(param_side) == null:
		return Vector3(95.0, 0.0, deg_to_rad(110.0))
	return frames[param_side].get(param_frame, Vector3(95.0, 0.0, deg_to_rad(110.0)))

# ========================================================== построение списка
func rebuild_frames() -> void:
	for w in arm_rows_ARR:
		if is_instance_valid(w):
			w.queue_free()
	arm_rows_ARR.clear()
	for w in body_rows_ARR:
		if is_instance_valid(w):
			w.queue_free()
	body_rows_ARR.clear()
	if vbox == null or boxer == null:
		return

	# ---------- ЛЕВАЯ РУКА ----------
	add_group_label("ЛЕВАЯ РУКА  (углы в градусах)")
	for fr in ARM_FRAMES:
		add_arm_row(0, str(fr[0]), str(fr[1]))

	add_group_label("ПРАВАЯ РУКА")
	for fr in ARM_FRAMES:
		add_arm_row(1, str(fr[0]), str(fr[1]))

	# ---------- БОКСЁР ----------
	add_group_label("БОКСЁР  (собирается из кадров рук)")
	for fr in BODY_FRAMES:
		add_body_row(str(fr[0]), str(fr[1]), str(fr[2]), str(fr[3]))

	add_group_label("НОГИ / КОРПУС")
	add_leg_row("левая нога", "base_stance_L_Leg_angle")
	add_leg_row("правая нога", "base_stance_R_Leg_angle")
	add_group_label("КРИВЫЕ ФАЗ")
	add_curve_row("замах", "swing_curve")
	add_curve_row("выброс", "release_curve")
	add_curve_row("возврат", "back_curve")

func add_group_label(param_text:String) -> void:
	var gl:Label = Label.new()
	gl.text = "--- " + param_text + " ---"
	gl.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
	gl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(gl)
	arm_rows_ARR.push_back(gl)

## строка кадра руки: название | mag | угол° | [ЗАХВАТИТЬ] | [ПРИМЕНИТЬ]
func add_arm_row(param_side:int, param_frame:String, param_caption:String) -> void:
	var v:Vector3 = get_frame(param_side, param_frame)
	var hb:HBoxContainer = HBoxContainer.new()
	hb.custom_minimum_size = Vector2(WIDTH - 40, ROW_H)

	var name_l:Label = Label.new()
	name_l.text = param_caption
	name_l.custom_minimum_size = Vector2(150, 0)
	name_l.add_theme_font_size_override("font_size", FONT_SIZE)
	hb.add_child(name_l)

	var val_l:Label = Label.new()
	val_l.custom_minimum_size = Vector2(200, 0)
	val_l.text = "mag %.1f   угол %+.1f°   локоть %.0f°" % [v.x, rad_to_deg(v.y), rad_to_deg(v.z)]
	val_l.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65))
	val_l.add_theme_font_size_override("font_size", FONT_SIZE)
	hb.add_child(val_l)

	var cap:Button = Button.new()
	cap.text = "ЗАХВАТИТЬ"
	cap.custom_minimum_size = Vector2(100, 22)
	cap.add_theme_font_size_override("font_size", 10)
	cap.pressed.connect(capture_frame.bind(param_side, param_frame))
	hb.add_child(cap)

	var app:Button = Button.new()
	app.text = "ПРИМЕНИТЬ"
	app.custom_minimum_size = Vector2(100, 22)
	app.add_theme_font_size_override("font_size", 10)
	app.pressed.connect(apply_frame.bind(param_side, param_frame))
	hb.add_child(app)

	vbox.add_child(hb)
	arm_rows_ARR.push_back(hb)

## строка кадра боксёра: [ПРИМЕНИТЬ] ставит сразу обе руки
func add_body_row(param_key:String, param_caption:String, param_l:String, param_r:String) -> void:
	var hb:HBoxContainer = HBoxContainer.new()
	hb.custom_minimum_size = Vector2(WIDTH - 40, ROW_H)

	var name_l:Label = Label.new()
	name_l.text = param_caption
	name_l.custom_minimum_size = Vector2(150, 0)
	name_l.add_theme_font_size_override("font_size", FONT_SIZE)
	hb.add_child(name_l)

	var val_l:Label = Label.new()
	val_l.custom_minimum_size = Vector2(200, 0)
	val_l.text = "L: %s   R: %s" % [param_l, param_r]
	val_l.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95))
	val_l.add_theme_font_size_override("font_size", 11)
	hb.add_child(val_l)

	var app:Button = Button.new()
	app.text = "СОБРАТЬ"
	app.custom_minimum_size = Vector2(100, 22)
	app.add_theme_font_size_override("font_size", 10)
	app.pressed.connect(apply_body_frame.bind(param_key, param_l, param_r))
	hb.add_child(app)

	vbox.add_child(hb)
	body_rows_ARR.push_back(hb)

func add_leg_row(param_caption:String, param_prop:String) -> void:
	var hb:HBoxContainer = HBoxContainer.new()
	hb.custom_minimum_size = Vector2(WIDTH - 40, ROW_H)
	var name_l:Label = Label.new()
	name_l.text = param_caption
	name_l.custom_minimum_size = Vector2(150, 0)
	name_l.add_theme_font_size_override("font_size", FONT_SIZE)
	hb.add_child(name_l)

	var slider:HSlider = HSlider.new()
	slider.min_value = -180.0
	slider.max_value = 180.0
	slider.step = 0.5
	slider.value = rad_to_deg(float(boxer.get(param_prop)))
	slider.custom_minimum_size = Vector2(220, 0)
	var val_l:Label = Label.new()
	val_l.custom_minimum_size = Vector2(80, 0)
	val_l.text = "%+.1f°" % slider.value
	val_l.add_theme_font_size_override("font_size", FONT_SIZE)
	slider.value_changed.connect(func(v:float):
		boxer.set(param_prop, deg_to_rad(v))
		val_l.text = "%+.1f°" % v
		if param_prop.ends_with("L_Leg_angle"):
			boxer.L_Leg_Marker._reset_Marker(deg_to_rad(v))
		else:
			boxer.R_Leg_Marker._reset_Marker(deg_to_rad(v)))
	hb.add_child(slider)
	hb.add_child(val_l)
	vbox.add_child(hb)
	body_rows_ARR.push_back(hb)

func add_curve_row(param_caption:String, param_key:String) -> void:
	var hb:HBoxContainer = HBoxContainer.new()
	hb.custom_minimum_size = Vector2(WIDTH - 40, ROW_H)
	var name_l:Label = Label.new()
	name_l.text = param_caption
	name_l.custom_minimum_size = Vector2(150, 0)
	name_l.add_theme_font_size_override("font_size", FONT_SIZE)
	hb.add_child(name_l)

	var names:Array = ["линейно", "плавно→резко", "очень резко", "smooth", "резко→плавно"]
	var opt:OptionButton = OptionButton.new()
	opt.custom_minimum_size = Vector2(180, 22)
	for i in names.size():
		opt.add_item(str(names[i]), i)
	opt.selected = int(G.TUNER_CURVES.get(param_key, 6))
	opt.item_selected.connect(func(idx:int):
		G.TUNER_CURVES[param_key] = idx
		status_label.text = "%s = %s" % [param_caption, names[idx]])
	hb.add_child(opt)

	vbox.add_child(hb)
	body_rows_ARR.push_back(hb)

## Поставить боксёру кадр "джэб" = левая в swing, правая в block и т.д.~
func apply_body_frame(param_key:String, param_l:String, param_r:String) -> void:
	set_mode(true)
	Drag_Marker_EX_class.editor_drag_enabled = true
	apply_frame(0, param_l)
	apply_frame(1, param_r)
	status_label.text = "собран кадр боксёра: " + param_key

# ========================================================== живой бой
func _btn_cross() -> void:
	if boxer != null:
		set_mode(false)
		boxer._start_cross(); boxer.boxer_state = Rigid_Boxer_class.S.CROSS

func _btn_jab() -> void:
	if boxer != null:
		set_mode(false)
		boxer._start_jab(); boxer.boxer_state = Rigid_Boxer_class.S.JAB

func _btn_upper_l() -> void:
	if boxer != null:
		set_mode(false)
		boxer._start_uppercut(Rigid_Boxer_class.LEFT_HAND)

func _btn_upper_r() -> void:
	if boxer != null:
		set_mode(false)
		boxer._start_uppercut(Rigid_Boxer_class.RIGHT_HAND)

func _btn_block() -> void:
	if boxer != null:
		set_mode(false)
		boxer._start_block()

func _btn_ko() -> void:
	if boxer != null:
		set_mode(false)
		boxer._start_KNOCKOUT()

# ========================================================== запись
func _btn_rec() -> void:
	if G.GAME_MANAGER == null:
		return
	G.MOTION.toggle(G.GAME_MANAGER.Boxer_LEFT)
	refresh_rec_label()

func _btn_jerks() -> void:
	if G.MOTION == null or G.MOTION.frames.is_empty():
		rec_status.text = "записи нет - нажми REC и побей"
		return
	var jerks:Array = G.MOTION.find_jerks(0.09)
	rec_status.text = "кадров: %d  рывков: %d  плавность: %.2f" % [
		G.MOTION.frames.size(), jerks.size(), G.MOTION.average_step()]
	if jerks.size() > 0:
		var parts:Array = []
		for j in jerks.slice(0, 5):
			parts.append("f%d(%.0f°)" % [int(j[0]), rad_to_deg(float(j[1]))])
		status_label.text = "рывки: " + ", ".join(parts)

func _btn_save() -> void:
	if G.MOTION == null or G.MOTION.frames.is_empty():
		return
	var path:String = "user://motion_%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	G.MOTION.save_to_json(path)
	rec_status.text = "сохранено"

func refresh_rec_label() -> void:
	if rec_status == null:
		return
	rec_status.text = "● ЗАПИСЬ кадров: %d" % G.MOTION.frames.size() if (G.MOTION != null and G.MOTION.is_recording) else "запись выкл"

# ========================================================== live-замеры
func update_hit_readout() -> void:
	if hit_label == null or G.GAME_MANAGER == null:
		return
	var me:Rigid_Boxer_class = G.GAME_MANAGER.Boxer_LEFT
	var foe:Rigid_Boxer_class = G.GAME_MANAGER.Boxer_RIGHT
	if me == null or foe == null:
		return
	var head:Vector2 = foe.Head_Marker.body_node.global_position
	var head_r:float = foe.Sensor_HEAD.sensor_Radius if foe.Sensor_HEAD != null else 32.0
	var dl:float = me.L_Arm_Marker.Fist_node.global_position.distance_to(head)
	var dr:float = me.R_Arm_Marker.Fist_node.global_position.distance_to(head)
	hit_label.text = "кулак→голова   L %5.1f %s    R %5.1f %s    (порог %.0f)   дистанция %.0f" % [
		dl, ("ПОПАЛ" if dl < head_r * 2.2 else "мимо"),
		dr, ("ПОПАЛ" if dr < head_r * 2.2 else "мимо"),
		head_r * 2.2, me.position.distance_to(foe.position)]

# ========================================================== управление
func open_ui() -> void:
	var b:Rigid_Boxer_class = null
	if G.GAME_MANAGER != null:
		b = G.GAME_MANAGER.Boxer_LEFT
	bind_boxer(b)
	panel.visible = true
	is_open = true
	G.TUNER_OPEN = true
	update_mode_label()

func hide_ui() -> void:
	if panel != null:
		panel.visible = false
	is_open = false
	G.TUNER_OPEN = false
	Drag_Marker_EX_class.editor_drag_enabled = false
	if editor_mode:
		unfreeze_body()
		editor_mode = false

func _process(_delta:float) -> void:
	if not is_open:
		return
	if G.MOTION != null and G.MOTION.is_recording:
		refresh_rec_label()
	if not editor_mode:
		update_hit_readout()

func _input(event:InputEvent) -> void:
	var is_hotkey:bool = false
	if event is InputEventKey and event.pressed and not event.echo:
		is_hotkey = event.keycode == KEY_T or event.keycode == KEY_F1
	if (event.is_action_pressed("tuner_switch") and not event.is_echo()) or is_hotkey:
		if is_open: hide_ui()
		else: open_ui()
		get_viewport().set_input_as_handled()
		return

	if not is_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_L:
				toggle_mode()
				get_viewport().set_input_as_handled()
			KEY_R:
				if editor_mode and boxer != null:
					boxer.base_stance()
					read_current_frames()
					rebuild_frames()
			KEY_C:
				copy_pose_to_clipboard()
				get_viewport().set_input_as_handled()

func copy_pose_to_clipboard() -> void:
	if boxer == null:
		return
	var out:String = "# кадры рук (magnitude, angle_rad, elbow_rad)\n"
	for side in [0, 1]:
		out += "\n# === %s ARM ===\n" % ("LEFT" if side == 0 else "RIGHT")
		for fr in ARM_FRAMES:
			var v:Vector3 = get_frame(side, str(fr[0]))
			out += "%s: Vector2(%.4f, %.6f)  # %.1f° elbow %.0f°\n" % [
				fr[0], v.x, v.y, rad_to_deg(v.y), rad_to_deg(v.z)]
	DisplayServer.clipboard_set(out)
	status_label.text = "позы скопированы в буфер обмена"
