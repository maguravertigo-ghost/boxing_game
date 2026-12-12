## HUD - for visualise process modes (enabled/disabled/inherited - signs: + / - / #) of list of nodes
class_name DEBUG_PROCESS_class
extends Control

# --- ЕДИНСТВЕННЫЙ ЭКСПОРТ: массив узлов для мониторинга ---
@export var NODES: Array[Node] = []

# --- Внутренние переменные ---
var main_container: Control
var panel: Panel
var _is_visible: bool = false


func _ready() -> void:
	# Создаём каркас окна один раз при старте
	build_window_frame()
	
	self.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# По умолчанию окно не должно перехватывать мышь
	main_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# По умолчанию скрываем окно
	hide_ui()


func _process(_delta: float) -> void:
	# Если окно видимо — обновляем состояние узлов в реальном времени
	if _is_visible:
		#update_all_rows()
		pass


func _input(event: InputEvent) -> void:
	# Обработка клавиш
	if event.is_action_pressed("debug_process_on"):
		if not _is_visible:
			# Собираем UI заново
			build_ui_content()
			show_ui()
		get_viewport().set_input_as_handled()
	
	if event.is_action_pressed("debug_process_off"):
		if _is_visible:
			# Удаляем всё содержимое, кроме каркаса
			clear_ui_content()
			hide_ui()
		get_viewport().set_input_as_handled()


# --- ПОСТРОЕНИЕ КАРКАСА ОКНА (без содержимого) ---
func build_window_frame() -> void:
	# Получаем реальный размер экрана
	var screen_size = get_viewport().get_visible_rect().size
	
	# 1. ОСНОВНОЙ КОНТЕЙНЕР (на весь экран) — СВЕТЛО-СЕРЫЙ
	main_container = Control.new()
	main_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_container.modulate = Color(0.95, 0.95, 0.95, 1.0) # Светло-серый фон
	add_child(main_container)
	
	# 2. ПАНЕЛЬ — тоже светло-серая, на весь экран
	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.modulate = Color(0.9, 0.9, 0.9, 1.0)
	
	# Тёмно-синяя рамка для контраста
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.9, 0.9, 0.9)
	style.border_width_left = 4
	style.border_width_right = 4
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.border_color = Color(0.1, 0.2, 0.6) # Тёмно-синий
	panel.add_theme_stylebox_override("panel", style)
	main_container.add_child(panel)
	
	# 3. ЗАГОЛОВОК — ТЁМНО-СИНИЙ, КРУПНЫЙ
	var title = Label.new()
	title.text = "DEBUG PROCESS VISUALISATION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title.add_theme_color_override("font_color", Color(0.1, 0.2, 0.6)) # Тёмно-синий
	title.add_theme_font_size_override("font_size", 32)
	
	title.position = Vector2(0, 30)
	title.size = Vector2(screen_size.x, 60)
	panel.add_child(title)


# --- СОЗДАНИЕ СОДЕРЖИМОГО ОКНА (категории и строки) ---
func build_ui_content() -> void:
	# Если уже есть потомки, кроме заголовка — сначала удаляем
	clear_ui_content()
	
	var screen_size = get_viewport().get_visible_rect().size
	
	# 1. СКРОЛЛ — с отступами по краям и с вертикальной прокруткой
	var scroll = ScrollContainer.new()
	scroll.position = Vector2(40, 100)
	scroll.size = Vector2(screen_size.x - 80, screen_size.y - 160)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	
	# 2. VBoxContainer внутри скролла
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_FILL
	vbox.size_flags_vertical = Control.SIZE_FILL
	scroll.add_child(vbox)
	
	# 3. ГРУППИРУЕМ УЗЛЫ ПО ИМЕНИ КЛАССА
	var groups: Dictionary = {} # Ключ: имя класса, Значение: массив узлов
	
	for node:Node in NODES:
		if node == null:
			continue
		
		# Получаем имя класса
		var Class_Name: String
		if node.has_method("get_class"):
			Class_Name = node.get_class()
		else:
			Class_Name = "Unknown"
		
		# Добавляем в группу
		if not groups.has(Class_Name):
			groups[Class_Name] = []
		groups[Class_Name].append(node)
	
	# 4. ОТРИСОВЫВАЕМ КАТЕГОРИИ И СТРОКИ
	for Class_Name in groups:
		# --- Приведение типа ---
		var raw_list = groups[Class_Name]
		var node_list: Array = []
		if raw_list is Array:
			node_list = raw_list
		
		if node_list.is_empty() and raw_list != null:
			continue
		
		# --- Заголовок категории — СИНИЙ ---
		var cat_label = Label.new()
		cat_label.text = "--- " + Class_Name + " ---"
		cat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cat_label.add_theme_color_override("font_color", Color(0.1, 0.3, 0.8)) # Синий
		cat_label.add_theme_font_size_override("font_size", 20)
		cat_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cat_label.custom_minimum_size = Vector2(0, 40)
		vbox.add_child(cat_label)
		
		# --- Строки узлов ---
		for node:Node in node_list:
			var row = create_node_row(node)
			vbox.add_child(row)
		
		# --- Разделитель между категориями ---
		var separator = HSeparator.new()
		separator.custom_minimum_size = Vector2(0, 15)
		separator.modulate = Color(0.5, 0.5, 0.5, 0.5)
		vbox.add_child(separator)


# --- СОЗДАНИЕ ОДНОЙ СТРОКИ УЗЛА ---
func create_node_row(node: Node) -> Control:
	var row = HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 30)
	row.size_flags_horizontal = Control.SIZE_FILL
	
	# Имя узла — ЧЁРНОЕ
	var name_label = Label.new()
	name_label.text = node.name
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_color_override("font_color", Color(0, 0, 0)) # Чёрный
	name_label.add_theme_font_size_override("font_size", 16)
	row.add_child(name_label)
	
	# --- Индикаторы состояния (справа) ---
	var right_container = HBoxContainer.new()
	right_container.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	right_container.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(right_container)
	
	# 1. Индикатор видимости
	var visible_label = Label.new()
	visible_label.custom_minimum_size = Vector2(60, 0)
	visible_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	visible_label.add_theme_font_size_override("font_size", 14)
	right_container.add_child(visible_label)
	
	# 2. Основной статус (process_mode)
	var status_label = Label.new()
	status_label.custom_minimum_size = Vector2(120, 0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.add_theme_font_size_override("font_size", 16)
	right_container.add_child(status_label)
	
	# 3. Эффективный режим (если inherited)
	var effective_label = Label.new()
	effective_label.custom_minimum_size = Vector2(140, 0)
	effective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	effective_label.add_theme_font_size_override("font_size", 14)
	right_container.add_child(effective_label)
	
	# Сохраняем ссылку на узел в метаданных строки
	row.set_meta("target_node", node)
	row.set_meta("visible_label", visible_label)
	row.set_meta("status_label", status_label)
	row.set_meta("effective_label", effective_label)
	
	return row


# --- ОБНОВЛЕНИЕ ВСЕХ СТРОК ---
func update_all_rows() -> void:
	# Ищем VBox внутри панели
	var vbox = null
	for child in panel.get_children():
		if child is ScrollContainer:
			vbox = child.get_child(0)
			break
	
	if vbox == null:
		return
	
	for child in vbox.get_children():
		if child is HBoxContainer:
			update_single_row(child)


# --- ОБНОВЛЕНИЕ ОДНОЙ СТРОКИ ---
func update_single_row(row: HBoxContainer) -> void:
	var node = row.get_meta("target_node")
	if node == null:
		return
	
	var visible_label: Label = row.get_meta("visible_label")
	var status_label: Label = row.get_meta("status_label")
	var effective_label: Label = row.get_meta("effective_label")
	
	if status_label == null:
		return
	
	# --- 1. Видимость ---
	if node is CanvasItem:
		# Узел имеет визуальное представление
		if node.visible:
			visible_label.text = "[V]"
			visible_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.2)) # зелёный
		else:
			visible_label.text = "[H]"
			visible_label.add_theme_color_override("font_color", Color(0.8, 0.2, 0.2)) # красный
	else:
		# Узел не имеет визуального представления (чистый Node, например)
		visible_label.text = "—"
		visible_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5)) # серый
	
	# --- 2. Основной режим ---
	var mode = node.process_mode
	var mode_text: String
	var mode_color: Color
	
	match mode:
		Node.PROCESS_MODE_INHERIT:
			mode_text = "[INH] (наследование)"
			mode_color = Color(1.0, 0.8, 0.2) # жёлтый
		Node.PROCESS_MODE_PAUSABLE:
			mode_text = "[ON] (включён)"
			mode_color = Color(0.2, 0.8, 0.2) # зелёный
		Node.PROCESS_MODE_ALWAYS:
			mode_text = "[ON] (включён)"
			mode_color = Color(0.2, 0.8, 0.2) # зелёный
		Node.PROCESS_MODE_DISABLED:
			mode_text = "[OFF] (отключён)"
			mode_color = Color(0.8, 0.2, 0.2) # красный
		_:
			mode_text = "неизвестно"
			mode_color = Color(0.5, 0.5, 0.5) # серый
	
	status_label.text = mode_text
	status_label.add_theme_color_override("font_color", mode_color)
	
	# --- 3. Эффективный режим (если узел в режиме наследования) ---
	if mode == Node.PROCESS_MODE_INHERIT:
		var parent = node.get_parent()
		var effective_text: String
		var effective_color: Color
		
		while parent != null:
			if parent.process_mode != Node.PROCESS_MODE_INHERIT:
				break
			parent = parent.get_parent()
		
		if parent == null:
			# Дошли до корня сцены
			var root = node.get_tree().current_scene
			if root:
				match root.process_mode:
					Node.PROCESS_MODE_PAUSABLE:
						effective_text = "→ PAUSABLE"
						effective_color = Color(0.2, 0.8, 0.2)
					Node.PROCESS_MODE_ALWAYS:
						effective_text = "→ ALWAYS"
						effective_color = Color(0.2, 0.8, 0.2)
					Node.PROCESS_MODE_DISABLED:
						effective_text = "→ DISABLED"
						effective_color = Color(0.8, 0.2, 0.2)
					_:
						effective_text = "→ UNKNOWN"
						effective_color = Color(0.5, 0.5, 0.5)
			else:
				effective_text = "→ UNKNOWN"
				effective_color = Color(0.5, 0.5, 0.5)
		else:
			match parent.process_mode:
				Node.PROCESS_MODE_PAUSABLE:
					effective_text = "→ PAUSABLE"
					effective_color = Color(0.2, 0.8, 0.2)
				Node.PROCESS_MODE_ALWAYS:
					effective_text = "→ ALWAYS"
					effective_color = Color(0.2, 0.8, 0.2)
				Node.PROCESS_MODE_DISABLED:
					effective_text = "→ DISABLED"
					effective_color = Color(0.8, 0.2, 0.2)
				_:
					effective_text = "→ UNKNOWN"
					effective_color = Color(0.5, 0.5, 0.5)
		
		effective_label.text = effective_text
		effective_label.add_theme_color_override("font_color", effective_color)
		effective_label.visible = true
	else:
		effective_label.visible = false


# --- ОЧИСТКА СОДЕРЖИМОГО (кроме заголовка) ---
func clear_ui_content() -> void:
	# Удаляем все дочерние элементы панели, кроме заголовка
	for child in panel.get_children():
		if child is ScrollContainer:
			child.queue_free()


# --- ПОКАЗАТЬ / СКРЫТЬ ---
func show_ui() -> void:
	z_index = 4000
	z_as_relative = false
	
	_is_visible = true
	main_container.visible = true
	main_container.mouse_filter = Control.MOUSE_FILTER_STOP # Блокируем клики сквозь окно
	update_all_rows()


func hide_ui() -> void:
	_is_visible = false
	main_container.visible = false
	main_container.mouse_filter = Control.MOUSE_FILTER_IGNORE # Разрешаем клики сквозь окно
