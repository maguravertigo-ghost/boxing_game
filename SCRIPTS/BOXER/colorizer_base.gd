## Базовый класс для Colorizer'ов
class_name Colorizer_Base_class
extends Node

# === ССЫЛКИ НА ЧАСТИ ТЕЛА (Sprite2D) ===
@export var target_nodes: Array[Sprite2D] = []

# === КОЛИЧЕСТВО ЦВЕТОВ ===
@export var colors_count: int = 3

# Храним материалы для каждого узла
var _materials: Dictionary = {}

func _ready() -> void:
	for node in target_nodes:
		if node:
			_setup_material(node)

# === НАСТРОЙКА МАТЕРИАЛА ===
func _setup_material(node: Sprite2D) -> void:
	if not node:
		return
	
	var material: ShaderMaterial = node.material as ShaderMaterial
	if not material:
		material = ShaderMaterial.new()
		node.material = material
	
	if not material.shader:
		var shader: Shader = load("res://ASSETS/SHADERS/colorizer.gdshader")
		if shader:
			material.shader = shader
	
	_materials[node] = material

# === ПРИМЕНЕНИЕ ПАЛИТРЫ ===
func apply_palette() -> void:
	pass
