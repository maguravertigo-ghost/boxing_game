## Интерактивная горячая точка (кнопка/зона)
class_name Hot_Spot_class
extends ColorRect

# === СИГНАЛЫ ===
signal hovered()          # Курсор наведён
signal unhovered()        # Курсор убран
signal pressed()          # Нажата ЛКМ (внутри области)
signal released()         # Отпущена ЛКМ (внутри области)

# === НАСТРОЙКИ ===
@export var disabled: bool = false

# === СОСТОЯНИЯ ===
var is_hovered: bool = false
var is_pressed: bool = false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	
	# === ПОДКЛЮЧАЕМ СИГНАЛЫ (ВАЖНО!) ===
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

# === ВХОД/ВЫХОД КУРСОРА ===
func _on_mouse_entered() -> void:
	if disabled:
		return
	
	is_hovered = true
	hovered.emit()

func _on_mouse_exited() -> void:
	is_hovered = false
	is_pressed = false
	unhovered.emit()

# === ОБРАБОТКА СОБЫТИЙ МЫШИ ===
func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_pressed = true
			pressed.emit()
		else:
			is_pressed = false
			released.emit()

# === ПРОГРАММНЫЕ МЕТОДЫ ===
func set_disabled(value: bool) -> void:
	disabled = value

func reset_state() -> void:
	is_hovered = false
	is_pressed = false
