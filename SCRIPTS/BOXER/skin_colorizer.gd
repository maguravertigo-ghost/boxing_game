## For all skin
class_name Skin_Colorizer_class
extends Colorizer_Base_class

# === ЭКСПОРТ: МАССИВ SPRITE2D ДЛЯ КОЖИ ===
@export var skin_textures: Array[Sprite2D]

# Colors of BASE BOXER skin (parts) /// #99564d / #6a3924 / #4f2124
@export var base_color_0: Color = Color("99564d")  # Светлый (из шаблона)
@export var base_color_1: Color = Color("6a3924")  # Средний (из шаблона)
@export var base_color_2: Color = Color("4f2124")  # Тёмный (из шаблона)

# === НОВЫЕ ЦВЕТА (из головы боксёра) ===
# Эти цвета меняются для каждого боксёра
@export var new_color_0: Color = Color.WHITE   # Будет заменено из головы
@export var new_color_1: Color = Color.WHITE   # Будет заменено из головы
@export var new_color_2: Color = Color.WHITE   # Будет заменено из головы

var skin_base_colors: Array[Color] = []
var skin_new_colors: Array[Color] = []

func _ready() -> void:
	_load_colors_from_export()
	target_nodes = skin_textures
	super._ready()
	apply_palette()

func _load_colors_from_export() -> void:
	# Базовые цвета — всегда из шаблона
	skin_base_colors.clear()
	skin_base_colors = [base_color_0, base_color_1, base_color_2]
	# Новые цвета — из головы
	skin_new_colors.clear()
	skin_new_colors = [new_color_0, new_color_1, new_color_2]

func apply_palette() -> void:
	_load_colors_from_export()
	
	if skin_base_colors.size() == 0 or skin_new_colors.size() == 0:
		prints("EXEPTION: WARNING: at : apply_palette() :: skin_base_colors.size() == 0 or skin_new_colors.size() == 0")
		return
	
	var count: int = min(skin_base_colors.size(), skin_new_colors.size(), 8)
	colors_count = count
	
	for node in _materials.keys():
		var material: ShaderMaterial = _materials[node]
		if not material:
			continue
		
		material.set_shader_parameter("colors_count", count)
		
		for i in range(8):
			var base_color: Color = skin_base_colors[i] if i < count else Color.BLACK
			var new_color: Color = skin_new_colors[i] if i < count else Color.BLACK
			
			material.set_shader_parameter("base_color_" + str(i), base_color)
			material.set_shader_parameter("new_color_" + str(i), new_color)
	
	#prints("Skin colors applied:", skin_new_colors)

# === УСТАНОВКА ЦВЕТОВ ИЗ ГОЛОВЫ ===
func set_skin_colors_from_head(color1: Color, color2: Color, color3: Color) -> void:
	new_color_0 = color1
	new_color_1 = color2
	new_color_2 = color3
	
	skin_new_colors = [color1, color2, color3]
	apply_palette()
