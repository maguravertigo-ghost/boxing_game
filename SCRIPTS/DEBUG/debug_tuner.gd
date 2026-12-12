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

	# --- кнопки живого боя: жмём и сразу чувствуем удар ---
	punch_bar = HBoxContainer.new()
	punch_bar.position = Vector2(8, 54)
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
	scroll.position = Vector2(8, 86)
	scroll.size = Vector2(WIDTH - 16, 530)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)

	vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_FILL
	scroll.add_child(vbox)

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
	return float(raw)

func get_row_value_str(r:Dictionary) -> String:
	if r.kind == "curve":
		var names:Array = ["линейно", "плавно->резко", "очень резко", "smooth", "резко->плавно"]
		var idx:int = int(get_row_value_float(r))
		return str(names[clampi(idx, 0, names.size() - 1)])
	var v:float = get_row_value_float(r)
	if r.kind == "deg":
		return "%.0f°" % v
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
	obj.set(r.prop, param_value)

# ========================================================== обработка
func _on_slider_changed(param_value:float, param_row:int, param_label:Label) -> void:
	if param_row < 0 or param_row >= rows.size():
		return
	var r:Dictionary = rows[param_row]
	set_row_value(r, param_value)
	param_label.text = get_row_value_str(r)

func _input(event:InputEvent) -> void:
	if event.is_action_pressed("tuner_switch") and not event.is_echo():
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
