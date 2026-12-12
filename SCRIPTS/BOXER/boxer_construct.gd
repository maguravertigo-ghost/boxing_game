## Конструктор боксёра
class_name Boxer_Construct_class
extends Node

var color0_pos:Vector2 = Vector2(15, 28)
var color1_pos:Vector2 = Vector2(16, 28)
var color1_fix_pos:Vector2 = Vector2(15, 30)
var color2_pos:Vector2 = Vector2(15, 29)

var exeption_Little_Head:bool = false

func _ready() -> void:
	G.BOXER_CONSTRUCT = self

func create_boxer(boxer_data:Boxer_DATA_class, param_Boxer_link:Rigid_Boxer_class) -> void:
	# link to data~
	param_Boxer_link.boxer_data = boxer_data
	
	# fix~
	exeption_Little_Head = false
	if boxer_data._name == "Pavol Kovach":
		exeption_Little_Head = true
	
	# 1. Fix name~
	param_Boxer_link.Boxer_name = boxer_data._name
	
	# 2. Attach head texture~
	if boxer_data.head_0:
		param_Boxer_link.head_sprite.texture = boxer_data.head_0
	
	# 3. Extract skin color from head texture~
	var skin_colors:Array[Color] = _extract_skin_colors(param_Boxer_link)
	
	# 4. Apply colors to entire body~
	if param_Boxer_link.Skin_Colorizer and skin_colors.size() >= 3:
		# Базовые цвета уже заданы в Skin_Colorizer (из BASE_BOXER)
		# Меняем только новые цвета (из головы)
		param_Boxer_link.Skin_Colorizer.set_skin_colors_from_head(
			skin_colors[0],  # Светлый
			skin_colors[1],  # Средний
			skin_colors[2]   # Тёмный
		)
	
	# 5. Остальные цвета
	#param_Boxer_link.Gloves_Colorizer.set_gloves_color(boxer_data.gloves_color, boxer_data.laces_color)
	#param_Boxer_link.Pants_Colorizer.set_pants_color(boxer_data.pants_color)
	#param_Boxer_link.Shoes_Colorizer.set_shoes_color(boxer_data.shoes_color)
	
	# custom parts~
	
	# tatoos~
	# body~tatoos~
	if boxer_data.tatto_body != null:
		param_Boxer_link.Body_tatoo.texture = boxer_data.tatto_body
	else:
		param_Boxer_link.Body_tatoo.texture = G.TEX.EMPTY_SPRITE
	# arms~tatoos~
	# R arm~tatoo
	if boxer_data.tatto_R_shoulder != null:
		param_Boxer_link.R_shoulder_tatoo.texture = boxer_data.tatto_R_shoulder
	else:
		param_Boxer_link.R_shoulder_tatoo.texture = G.TEX.EMPTY_SPRITE
	if boxer_data.tatto_R_forearm != null:
		param_Boxer_link.R_forearm_tatoo.texture = boxer_data.tatto_R_forearm
	else:
		param_Boxer_link.R_forearm_tatoo.texture = G.TEX.EMPTY_SPRITE
	# L arm~tatoo
	if boxer_data.tatto_L_shoulder != null:
		param_Boxer_link.L_shoulder_tatoo.texture = boxer_data.tatto_L_shoulder
	else:
		param_Boxer_link.L_shoulder_tatoo.texture = G.TEX.EMPTY_SPRITE
	if boxer_data.tatto_L_forearm != null:
		param_Boxer_link.L_forearm_tatoo.texture = boxer_data.tatto_L_forearm
	else:
		param_Boxer_link.L_forearm_tatoo.texture = G.TEX.EMPTY_SPRITE
	# legs~tatoos~
	# R leg~tatoo
	if boxer_data.tatto_R_leg != null:
		param_Boxer_link.R_Leg_tatoo.texture = boxer_data.tatto_R_leg
	else:
		param_Boxer_link.R_Leg_tatoo.texture = G.TEX.EMPTY_SPRITE
	# L leg~tatoo
	if boxer_data.tatto_L_leg != null:
		param_Boxer_link.L_Leg_tatoo.texture = boxer_data.tatto_L_leg
	else:
		param_Boxer_link.L_Leg_tatoo.texture = G.TEX.EMPTY_SPRITE
	
	# gloves~
	if boxer_data.custom_R_glove != null:
		param_Boxer_link.R_glove_sprite.texture = boxer_data.custom_R_glove
	else:
		param_Boxer_link.R_glove_sprite.texture = G.TEX.base_R_glove
	if boxer_data.custom_L_glove != null:
		param_Boxer_link.L_glove_sprite.texture = boxer_data.custom_L_glove
	else:
		param_Boxer_link.L_glove_sprite.texture = G.TEX.base_L_glove
	
	# pants~
	if boxer_data.custom_pants != null:
		param_Boxer_link.pants_sprite.texture = boxer_data.custom_pants
	else:
		param_Boxer_link.pants_sprite.texture = G.TEX.EMPTY_SPRITE
	
	# shoes~
	# R leg~ shoe
	if boxer_data.custom_R_shoe != null:
		param_Boxer_link.R_shoe_sprite.texture = boxer_data.custom_R_shoe
	else:
		param_Boxer_link.R_shoe_sprite.texture = G.TEX.EMPTY_SPRITE
	# L leg~ shoe
	if boxer_data.custom_L_shoe != null:
		param_Boxer_link.L_shoe_sprite.texture = boxer_data.custom_L_shoe
	else:
		param_Boxer_link.L_shoe_sprite.texture = G.TEX.EMPTY_SPRITE
	
	# check if active career~
	if param_Boxer_link.Boxer_side == param_Boxer_link.Side_LEFT: # player boxer~
		if G.PLAYER_DATA.CAREER != null:
			# custom parts~
			print("Custom Parts - apply - not set yet")
			
			# custom parts~
			var Cutom_part_src:PLAYER_DATA_class.Active_Career_class = G.PLAYER_DATA.CAREER
			# tatoos~
			# body~tatoos~
			if Cutom_part_src.tatto_body != null:
				param_Boxer_link.Body_tatoo.texture = Cutom_part_src.tatto_body
			# arms~tatoos~
			# R arm~tatoo
			if Cutom_part_src.tatto_R_shoulder != null:
				param_Boxer_link.R_shoulder_tatoo.texture = Cutom_part_src.tatto_R_shoulder
			if Cutom_part_src.tatto_R_forearm != null:
				param_Boxer_link.R_forearm_tatoo.texture = Cutom_part_src.tatto_R_forearm
			# L arm~tatoo
			if Cutom_part_src.tatto_L_shoulder != null:
				param_Boxer_link.L_shoulder_tatoo.texture = Cutom_part_src.tatto_L_shoulder
			if Cutom_part_src.tatto_L_forearm != null:
				param_Boxer_link.L_forearm_tatoo.texture = Cutom_part_src.tatto_L_forearm
			# legs~tatoos~
			# R leg~tatoo
			if Cutom_part_src.tatto_R_leg != null:
				param_Boxer_link.R_Leg_tatoo.texture = Cutom_part_src.tatto_R_leg
			# L leg~tatoo
			if Cutom_part_src.tatto_L_leg != null:
				param_Boxer_link.L_Leg_tatoo.texture = Cutom_part_src.tatto_L_leg
			
			# gloves~
			if Cutom_part_src.custom_R_glove != null:
				param_Boxer_link.R_glove_sprite.texture = Cutom_part_src.custom_R_glove
			if Cutom_part_src.custom_L_glove != null:
				param_Boxer_link.L_glove_sprite.texture = Cutom_part_src.custom_L_glove
			
			# pants~
			if Cutom_part_src.custom_pants != null:
				param_Boxer_link.pants_sprite.texture = Cutom_part_src.custom_pants
			
			# shoes~
			# R leg~ shoe
			if Cutom_part_src.custom_R_shoe != null:
				param_Boxer_link.R_shoe_sprite.texture = Cutom_part_src.custom_R_shoe
			# L leg~ shoe
			if Cutom_part_src.custom_L_shoe != null:
				param_Boxer_link.L_shoe_sprite.texture = Cutom_part_src.custom_L_shoe
	
	print("Boxer created: ", param_Boxer_link.Boxer_name)

# === ИЗВЛЕЧЕНИЕ ЦВЕТОВ КОЖИ ПО КООРДИНАТАМ ===
func _extract_skin_colors(param_Boxer:Rigid_Boxer_class) -> Array[Color]:
	var result:Array[Color] = []
	
	var head_sprite:Sprite2D = param_Boxer.head_sprite
	var texture:Texture2D = head_sprite.texture
	var image:Image = texture.get_image()
	if not image:
		return _get_default_skin_colors()
	
	# Извлекаем цвета по координатам
	var color0:Color = _get_pixel_color(image, color0_pos)
	var true_pos_for_color_1:Vector2
	if exeption_Little_Head:
		true_pos_for_color_1 = color1_fix_pos
	else:
		true_pos_for_color_1 = color1_pos
	var color1:Color = _get_pixel_color(image, true_pos_for_color_1)
	var color2:Color = _get_pixel_color(image, color2_pos)
	
	# Сортируем от светлого к тёмному
	var colors:Array[Color] = [color0, color1, color2]
	colors.sort_custom(func(a, b): return a.v > b.v)
	
	return colors

# === ПОЛУЧЕНИЕ ЦВЕТА ПИКСЕЛЯ ===
func _get_pixel_color(image:Image, pos:Vector2) -> Color:
	var x:int = clamp(int(pos.x), 0, image.get_width() - 1)
	var y:int = clamp(int(pos.y), 0, image.get_height() - 1)
	
	return image.get_pixel(x, y)

# === СТАНДАРТНЫЕ ЦВЕТА КОЖИ === #6b3924 / #99564d / #4f2124
func _get_default_skin_colors() -> Array[Color]:
	return [
		Color("99564d"),  # Светлый 
		Color("6b3924"),  # Средний
		Color("4f2124")   # Тёмный
	]
