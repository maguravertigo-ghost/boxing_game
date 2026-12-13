## TUNER~ - лаборатория боевых ощущений.
## Всё, что подгоняется "по ощущениям" после игры, живёт ЗДЕСЬ, в одном окне:
##   - позы (magnitude / angle) и сгиб локтя для апперкота
##   - скорости фаз (замах / выброс / возврат)
##   - кривая интерполяции каждой фазы (линейная / плавно-резкая / smooth)
##   - импульсы промаха апперкота и прыжка
##   - урон и стамина по ударам
##
## Клавиши:  T - открыть/закрыть окно,  R - сбросить всё к дефолту,
##           [ / ] - быстрый перебор строк,  Enter - применить,
##           C - скопировать текущие значения в буфер (готовый GDScript-блок).
##
## Значения применяются СРАЗУ к живому боксёру - не нужно перезапускать сцену.
class_name DEBUG_TUNER_class
extends CanvasLayer

const WIDTH:float = 560.0
const ROW_H:float = 26.0
const FONT_SIZE:int = 14

# === описание тюнимых параметров ===
# path - "узел.свойство" относительно боксёра, apply - как применить
var rows:Array = []
var row_widgets:Array = []
var selected:int = 0
var focus_path:String = ""
var is_open:bool = false

var boxer:Rigid_Boxer_class
var punch_bar:HBoxContainer
var rec_bar:HBoxContainer
var rec_status:Label
var hit_label:Label

## живые измерения~ попадание/дистанция
func update_hit_readout() -> void:
	if hit_label == null or G.GAME_MANAGER == null:
		return
	var me:Rigid_Boxer_class = G.GAME_MANAGER.Boxer_LEFT
	var foe:Rigid_Boxer_class = G.GAME_MANAGER.Boxer_RIGHT
	if me == null or foe == null:
		return
	var lf:Vector2 = me.L_Arm_Marker.Fist_node.global_position
	var rf:Vector2 = me.R_Arm_Marker.Fist_node.global_position
	var head:Vector2 = foe.Head_Marker.body_node.global_position
	var body:Vector2 = foe.Body_Marker.body_node.global_position
	var dl:float = lf.distance_to(head)
	var dr:float = rf.distance_to(head)
	var head_r:float = foe.Sensor_HEAD.sensor_Radius if foe.Sensor_HEAD != null else 32.0
	hit_label.text = "КУЛАК->ГОЛОВА  L: %5.1f %s   R: %5.1f %s   (радиус %d)\n" % [
		dl, ("ПОПАЛ" if dl < head_r * 2.2 else "мимо"),
		dr, ("ПОПАЛ" if dr < head_r * 2.2 else "мимо"),
		int(head_r * 2.2)]
	hit_label.text += "ЛОКОТЬ L: %3.0f°  R: %3.0f°    дистанция тел: %5.1f" % [
		_elbow_deg(me.L_Arm_Marker), _elbow_deg(me.R_Arm_Marker),
		me.position.distance_to(foe.position)]

func _elbow_deg(m:Drag_Arm_IK_EX_class) -> float:
	var a:Vector2 = m.Fist_node.global_position - m.Forearm_node.global_position
	var c:Vector2 = m.body_node.global_position - m.Forearm_node.global_position
	return rad_to_deg(a.angle_to(c))

var panel:Panel
var title:Label
var hint:Label
var vbox:VBoxContainer
var scroll:ScrollContainer

func _ready() -> void:
	G.TUNER = self
	process_mode = Node.PROCESS_MODE_ALWAYS # работает и на паузе~
	layer = 120
	build_frame()
	hide_ui()

# ========================================================== каркас окна
func build_frame() -> void:
	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(0, 0)
	panel.custom_minimum_size = Vector2(WIDTH, 640)
	var style:StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.07, 0.10, 0.94)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.25, 0.75, 0.55, 1.0)
	panel.add_theme_stylebox_override("panel", style)
	panel.size = Vector2(WIDTH, 640)
	add_child(panel)

	title = Label.new()
	title.text = "TUNER  ~~  ощущения боя"
	title.position = Vector2(12, 8)
	title.add_theme_color_override("font_color", Color(0.5, 1.0, 0.8))
	title.add_theme_font_size_override("font_size", 18)
	panel.add_child(title)

	hint = Label.new()
	hint.text = "T - закрыть   R - сброс   C - копировать   колесо/стрелки - выбор"
	hint.position = Vector2(12, 32)
	hint.add_theme_color_override("font_color", Color(0.6, 0.65, 0.7))
	hint.add_theme_font_size_override("font_size", 11)
	panel.add_child(hint)

	# --- запись движения: сыграл удар - посмотрел, где рывок ---
	rec_bar = HBoxContainer.new()
	rec_bar.position = Vector2(8, 54)
	rec_bar.size = Vector2(WIDTH - 16, 24)
	panel.add_child(rec_bar)
	for pair in [["● REC", "_btn_rec"], ["РЫВКИ", "_btn_jerks"], ["СОХРАНИТЬ", "_btn_save"]]:
		var rb:Button = Button.new()
		rb.text = pair[0]
		rb.custom_minimum_size = Vector2(104, 24)
		rb.add_theme_font_size_override("font_size", 11)
		rb.pressed.connect(Callable(self, pair[1]))
		rec_bar.add_child(rb)
	# --- живой ИНДИКАТОР: попадание / дистанция ---
	hit_label = Label.new()
	hit_label.add_theme_font_size_override("font_size", 12)
	hit_label.position = Vector2(8, 118)
	panel.add_child(hit_label)
	
	rec_status = Label.new()
	rec_status.add_theme_font_size_override("font_size", 11)
	rec_status.add_theme_color_override("font_color", Color(0.6, 0.9, 0.7))
	rec_bar.add_child(rec_status)

	# --- кнопки живого боя: жмём и сразу чувствуем удар ---
	punch_bar = HBoxContainer.new()
	punch_bar.position = Vector2(8, 82)
	punch_bar.size = Vector2(WIDTH - 16, 26)
	panel.add_child(punch_bar)
	for pair in [["CROSS", "_btn_cross"], ["JAB", "_btn_jab"], ["UPPERCUT L", "_btn_upper_l"],
			["UPPERCUT R", "_btn_upper_r"], ["BLOCK", "_btn_block"], ["KO", "_btn_ko"]]:
		var bttn:Button = Button.new()
		bttn.text = pair[0]
		bttn.custom_minimum_size = Vector2(84, 24)
		bttn.add_theme_font_size_override("font_size", 11)
		bttn.pressed.connect(Callable(self, pair[1]))
		punch_bar.add_child(bttn)

	scroll = ScrollContainer.new()
	scroll.position = Vector2(8, 168)
	scroll.size = Vector2(WIDTH - 16, 450)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)

	vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_FILL
	scroll.add_child(vbox)

# ========================================================== запись движения
func _btn_rec() -> void:
	if G.GAME_MANAGER == null:
		return
	G.MOTION.toggle(G.GAME_MANAGER.Boxer_LEFT)
	refresh_rec_label()

func _btn_jerks() -> void:
	if G.MOTION == null or G.MOTION.frames.is_empty():
		rec_status.text = "записи нет - нажми REC или F9 и побей"
		return
	var jerks:Array = G.MOTION.find_jerks(0.09)
	rec_status.text = "кадров: %d, рывков: %d, плавность: %.2f" % [
		G.MOTION.frames.size(), jerks.size(), G.MOTION.average_step()]
	if jerks.size() > 0:
		var parts:Array = []
		for j in jerks.slice(0, 6):
			parts.append("f%d(%.0f°)" % [int(j[0]), rad_to_deg(float(j[1]))])
		rec_status.text += "\nрывки: " + ", ".join(parts)

func _btn_save() -> void:
	if G.MOTION == null or G.MOTION.frames.is_empty():
		return
	var path:String = "user://motion_%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	G.MOTION.save_to_json(path)
	rec_status.text = "сохранено: " + path

func refresh_rec_label() -> void:
	if rec_status == null:
		return
	if G.MOTION != null and G.MOTION.is_recording:
		rec_status.text = "● ЗАПИСЬ  кадров: %d" % G.MOTION.frames.size()
	else:
		rec_status.text = "запись выкл"

# ========================================================== живой бой
func _btn_cross() -> void:
	if boxer != null:
		boxer._start_cross()
		boxer.boxer_state = Rigid_Boxer_class.S.CROSS

func _btn_jab() -> void:
	if boxer != null:
		boxer._start_jab()
		boxer.boxer_state = Rigid_Boxer_class.S.JAB

func _btn_upper_l() -> void:
	if boxer != null:
		boxer._start_uppercut(Rigid_Boxer_class.LEFT_HAND)

func _btn_upper_r() -> void:
	if boxer != null:
		boxer._start_uppercut(Rigid_Boxer_class.RIGHT_HAND)

func _btn_block() -> void:
	if boxer != null:
		boxer._start_block()

func _btn_ko() -> void:
	if boxer != null:
		boxer._start_KNOCKOUT()

# ========================================================== список параметров
## Пересобрать список тюнинга под живого боксёра~
func bind_boxer(param_boxer:Rigid_Boxer_class) -> void:
	if param_boxer == null:
		return
	rows.clear()
	boxer = param_boxer
	var b:Rigid_Boxer_class = param_boxer

	# --- АППЕРКОТ: вращение в плече, локоть ~110° ---
	rows.push_back(row_vec("Апперкот", "замах: угол кулака", b.L_ARM_Controller, "vec_windup_uppercut", 0, -PI, PI))
	rows.push_back(row_vec("Апперкот", "проворот: угол кулака", b.L_ARM_Controller, "vec_release_uppercut", 0, -PI, PI))
	rows.push_back(row_num("Апперкот", "сгиб локтя (градусы)", b.L_ARM_Controller, "uppercut_elbow_angle", "deg", 40.0, 170.0))
	rows.push_back(row_num("Апперкот", "промах: вперёд", b.L_ARM_Controller, "uppercut_miss_dash", "f", 0.0, 400.0))
	rows.push_back(row_num("Апперкот", "промах: вверх", b.L_ARM_Controller, "uppercut_miss_jump", "f", 0.0, 3.0))

	# --- СКОРОСТИ ФАЗ ---
	rows.push_back(row_num("Скорости", "cross: замах", b, "cross_swing_anim_speed", "f", 0.005, 0.5))
	rows.push_back(row_num("Скорости", "cross: выброс", b, "cross_release_anim_speed", "f", 0.005, 0.6))
	rows.push_back(row_num("Скорости", "jab: замах", b, "jab_swing_anim_speed", "f", 0.005, 0.5))
	rows.push_back(row_num("Скорости", "jab: выброс", b, "jab_release_anim_speed", "f", 0.005, 0.6))
	rows.push_back(row_num("Скорости", "uppercut: замах", b, "uppercut_swing_anim_speed", "f", 0.005, 0.5))
	rows.push_back(row_num("Скорости", "uppercut: проворот", b, "uppercut_release_anim_speed", "f", 0.005, 0.6))
	rows.push_back(row_num("Скорости", "возврат руки", b, "back_limb_anim_speed", "f", 0.005, 0.5))
	rows.push_back(row_num("Скорости", "в блок", b, "to_block_anim_speed", "f", 0.005, 0.5))

	# --- ФИЗИКА ---
	rows.push_back(row_num("Физика", "прыжок (jump_force)", b.PHYSICS, "jump_force", "f", 0.0, 600.0))
	rows.push_back(row_num("Физика", "подброс апперкотом", b.PHYSICS, "jump_uppercut", "f", 0.0, 600.0))
	rows.push_back(row_num("Физика", "гравитация", b.PHYSICS, "gravity", "f", 100.0, 3000.0))
	rows.push_back(row_num("Физика", "трение", b.PHYSICS, "friction", "f", 0.5, 1.0))

	# --- УРОН / СТАМИНА ---
	rows.push_back(row_num("Баланс", "урон cross", b, "DMG_cross", "f", 0.0, 40.0))
	rows.push_back(row_num("Баланс", "урон jab", b, "DMG_jab", "f", 0.0, 40.0))
	rows.push_back(row_num("Баланс", "урон uppercut", b, "DMG_uppercut", "f", 0.0, 40.0))
	rows.push_back(row_num("Баланс", "цена cross", b, "Cross_cost", "f", 0.0, 0.5))
	rows.push_back(row_num("Баланс", "цена jab", b, "Jab_cost", "f", 0.0, 0.5))
	rows.push_back(row_num("Баланс", "цена uppercut", b, "Uppercut_cost", "f", 0.0, 0.5))
	rows.push_back(row_num("Баланс", "блок: попаданий", b, "Block_hits_MAX", "f", 1.0, 10.0))

	# --- НОКДАУН (раскадровка падения) ---
	rows.push_back(row_num("Нокдаун", "A: корпус (подлёт)", b, "KO_body_angle_p0", "rad", -1.6, 1.6))
	rows.push_back(row_num("Нокдаун", "A: голова", b, "KO_head_angle_p0", "rad", -2.0, 2.0))
	rows.push_back(row_num("Нокдаун", "A: руки (угол)", b, "KO_arm_angle_p0", "rad", -3.2, 3.2))
	rows.push_back(row_num("Нокдаун", "A: локоть", b, "KO_arm_elbow_p0", "rad", 0.05, 3.1))
	rows.push_back(row_num("Нокдаун", "B: корпус (назад)", b, "KO_body_angle_p1", "rad", -1.6, 1.6))
	rows.push_back(row_num("Нокдаун", "B: голова", b, "KO_head_angle_p1", "rad", -2.0, 2.0))
	rows.push_back(row_num("Нокдаун", "C: корпус (падает)", b, "KO_body_angle_p2", "rad", -1.6, 1.6))
	rows.push_back(row_num("Нокдаун", "C: голова (к груди)", b, "KO_head_angle_p2", "rad", -2.0, 2.0))
	rows.push_back(row_num("Нокдаун", "C: локоть", b, "KO_arm_elbow_p2", "rad", 0.05, 3.1))
	rows.push_back(row_num("Нокдаун", "D: корпус (на полу)", b, "KO_body_angle_p3", "rad", -1.8, 1.8))
	rows.push_back(row_num("Нокдаун", "D: тело вниз", b, "KO_floor_body_offset", "f", 0.0, 260.0))
	rows.push_back(row_num("Нокдаун", "E: отскок - корпус", b, "KO_body_angle_p4", "rad", -1.8, 1.8))
	rows.push_back(row_num("Нокдаун", "E: руки вверх", b, "KO_arm_angle_p4", "rad", -3.2, 3.2))
	rows.push_back(row_num("Нокдаун", "E: локоть (прямые)", b, "KO_arm_elbow_p4", "rad", 0.05, 3.1))
	rows.push_back(row_num("Нокдаун", "E: тело (выше пола)", b, "KO_bounce_body_offset", "f", 0.0, 260.0))
	rows.push_back(row_num("Нокдаун", "скорость A", b, "KO_speed_p0", "f", 0.01, 0.5))
	rows.push_back(row_num("Нокдаун", "скорость B", b, "KO_speed_p1", "f", 0.01, 0.5))
	rows.push_back(row_num("Нокдаун", "скорость C", b, "KO_speed_p2", "f", 0.01, 0.5))
	rows.push_back(row_num("Нокдаун", "скорость D", b, "KO_speed_p3", "f", 0.01, 0.5))
	rows.push_back(row_num("Нокдаун", "скорость E", b, "KO_speed_p4", "f", 0.01, 0.5))

	# --- КРИВЫЕ (стиль перехода) ---
	rows.push_back(row_curve("Кривые", "замах (кривая)", "swing_curve"))
	rows.push_back(row_curve("Кривые", "выброс (кривая)", "release_curve"))
	rows.push_back(row_curve("Кривые", "возврат (кривая)", "back_curve"))

	rebuild_widgets()

func row_vec(param_group:String, param_label:String, param_obj:Object, param_prop:String, param_index:int, param_min:float, param_max:float) -> Dictionary:
	return {
		"group": param_group, "label": param_label, "obj": param_obj, "prop": param_prop,
		"kind": "vec", "index": param_index, "min": param_min, "max": param_max,
	}

func row_num(param_group:String, param_label:String, param_obj:Object, param_prop:String, param_kind:String, param_min:float, param_max:float) -> Dictionary:
	return {
		"group": param_group, "label": param_label, "obj": param_obj, "prop": param_prop,
		"kind": param_kind, "index": -1, "min": param_min, "max": param_max,
	}

func row_curve(param_group:String, param_label:String, param_key:String) -> Dictionary:
	return {
		"group": param_group, "label": param_label, "obj": null, "prop": param_key,
		"kind": "curve", "index": -1, "min": 0, "max": 4,
	}

# ========================================================== построение строк
func rebuild_widgets() -> void:
	for w in row_widgets:
		if is_instance_valid(w):
			w.queue_free()
	row_widgets.clear()

	var last_group:String = ""
	for i in rows.size():
		var r:Dictionary = rows[i]
		if r.group != last_group:
			last_group = r.group
			var gl:Label = Label.new()
			gl.text = "--- " + str(r.group).to_upper() + " ---"
			gl.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
			gl.add_theme_font_size_override("font_size", 13)
			vbox.add_child(gl)
			row_widgets.push_back(gl)

		var hb:HBoxContainer = HBoxContainer.new()
		hb.custom_minimum_size = Vector2(WIDTH - 40, ROW_H)

		var name_l:Label = Label.new()
		name_l.text = str(r.label)
		name_l.custom_minimum_size = Vector2(210, 0)
		name_l.add_theme_font_size_override("font_size", FONT_SIZE)
		hb.add_child(name_l)

		var val_l:Label = Label.new()
		val_l.custom_minimum_size = Vector2(120, 0)
		val_l.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65))
		val_l.add_theme_font_size_override("font_size", FONT_SIZE)
		val_l.text = get_row_value_str(r)
		hb.add_child(val_l)

		var slider:HSlider = HSlider.new()
		slider.min_value = r.min
		slider.max_value = r.max
		slider.step = (r.max - r.min) / 200.0
		slider.value = get_row_value_float(r)
		slider.custom_minimum_size = Vector2(150, 0)
		slider.value_changed.connect(_on_slider_changed.bind(i, val_l))
		hb.add_child(slider)

		vbox.add_child(hb)
		row_widgets.push_back(hb)

# ========================================================== чтение / запись
func get_row_value_float(r:Dictionary) -> float:
	if r.kind == "curve":
		return float(G.TUNER_CURVES.get(r.prop, 0))
	var obj:Object = r.obj
	if obj == null:
		return 0.0
	if r.kind == "vec":
		var v:Vector2 = obj.get(r.prop)
		return v[r.index]
	var raw = obj.get(r.prop)
	if raw == null:
		return 0.0
	if r.kind == "deg":
		return rad_to_deg(float(raw))
	if r.kind == "rad":
		return float(raw)
	return float(raw)

func get_row_value_str(r:Dictionary) -> String:
	if r.kind == "curve":
		var names:Array = ["линейно", "плавно->резко", "очень резко", "smooth", "резко->плавно"]
		var idx:int = int(get_row_value_float(r))
		return str(names[clampi(idx, 0, names.size() - 1)])
	var v:float = get_row_value_float(r)
	if r.kind == "deg":
		return "%.0f°" % v
	if r.kind == "rad":
		return "%.0f°" % rad_to_deg(v)
	if r.kind == "vec":
		return "%.3f" % v
	if abs(v) >= 100.0:
		return "%.1f" % v
	if abs(v) >= 1.0:
		return "%.2f" % v
	return "%.3f" % v

func set_row_value(r:Dictionary, param_value:float) -> void:
	if r.kind == "curve":
		G.TUNER_CURVES[r.prop] = int(round(param_value))
		return
	var obj:Object = r.obj
	if obj == null:
		return
	if r.kind == "vec":
		var v:Vector2 = obj.get(r.prop)
		v[r.index] = param_value
		obj.set(r.prop, v)
		return
	if r.kind == "deg":
		obj.set(r.prop, deg_to_rad(param_value))
		return
	if r.kind == "rad":
		obj.set(r.prop, param_value) # слайдер уже в радианах~
		return
	obj.set(r.prop, param_value)

# ========================================================== обработка
func _on_slider_changed(param_value:float, param_row:int, param_label:Label) -> void:
	if param_row < 0 or param_row >= rows.size():
		return
	var r:Dictionary = rows[param_row]
	set_row_value(r, param_value)
	param_label.text = get_row_value_str(r)

func _process(_delta:float) -> void:
	if not is_open:
		return
	if G.MOTION != null and G.MOTION.is_recording:
		refresh_rec_label()
	update_hit_readout()

func _input(event:InputEvent) -> void:
	# T / F1~ - дублируем напрямую (Godot мапит буквы по раскладке клавиатуры,
	# и на не-латинской раскладке action может не сработать)
	var is_hotkey:bool = false
	if event is InputEventKey and event.pressed and not event.echo:
		is_hotkey = event.keycode == KEY_T or event.keycode == KEY_F1
	if (event.is_action_pressed("tuner_switch") and not event.is_echo()) or is_hotkey:
		# окно переключается ВСЕГДА - и в бою, и в меню
		if is_open:
			hide_ui()
		else:
			open_ui()
		get_viewport().set_input_as_handled()
		return

	if not is_open:
		return

	if event.is_action_pressed("ui_cancel"):
		hide_ui()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_C:
				copy_to_clipboard()
				get_viewport().set_input_as_handled()
			KEY_R:
				reset_to_defaults()
				get_viewport().set_input_as_handled()
			KEY_DOWN:
				selected = mini(selected + 1, rows.size() - 1)
			KEY_UP:
				selected = maxi(selected - 1, 0)

func open_ui() -> void:
	# подхватываем живого боксёра при каждом открытии~
	var b:Rigid_Boxer_class = null
	if G.GAME_MANAGER != null:
		b = G.GAME_MANAGER.Boxer_LEFT
	bind_boxer(b)
	panel.visible = true
	is_open = true
	G.TUNER_OPEN = true

func hide_ui() -> void:
	if panel != null:
		panel.visible = false
	is_open = false
	G.TUNER_OPEN = false

# ========================================================== утилиты
func copy_to_clipboard() -> void:
	var out:String = "# === TUNER snapshot ===\n"
	var last_group:String = ""
	for r:Dictionary in rows:
		if r.group != last_group:
			last_group = r.group
			out += "\n# --- " + str(r.group) + " ---\n"
		out += str(r.label) + " = " + get_row_value_str(r) + "\n"
	DisplayServer.clipboard_set(out)
	prints("TUNER~ скопировано в буфер обмена")

func reset_to_defaults() -> void:
	prints("TUNER~ перезапусти сцену для сброса (дефолты живут в .tscn / скриптах)")
