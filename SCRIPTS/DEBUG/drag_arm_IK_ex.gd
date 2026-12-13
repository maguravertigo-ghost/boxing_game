## New take of Drag Maker for Arm (Hand) - now we use Node2D insted of Panel~
@icon("res://ASSETS/ICONS/icon_marker_arm.png")
class_name Drag_Arm_IK_EX_class
extends Drag_Marker_EX_class

# params~
# === ИНТЕРПОЛЯЦИЯ РУКИ ===
enum IS { NONE, INSTANT, LINEAR, ROTATE, JITTER, FOREARM, ROTARY_HOOK }
var interpolation_state: int = IS.NONE

# Параметры для интерполяции
var _interp_Koeff: float = 0.0
var _interp_speed: float = 0.0
var _interp_destination: float = 0.0  # MAX или MIN
var _interp_start_magnitude: float = 0.0
var _interp_start_angle: float = 0.0
var _interp_target_magnitude: float = 0.0
var _interp_target_angle: float = 0.0

# Для JITTER
var jitter_Koeff_dir: float = MAX
var jitter_base_angle: float = 0.0
var jitter_angle_MIN: float = 0.0
var jitter_angle_MAX: float = 0.0
var jitter_angle_offset: float = deg_to_rad(2.5)
var jitter_angle_offset_base: float = deg_to_rad(2.5)
var jitter_decay: float = 0.72 # пружинистое затухание~
var jitter_counter: int = 0
var jitter_counter_MAX: int = 6

# Для FOREARM
var _forearm_start_angle: float = 0.0
var _forearm_target_angle: float = 0.0

# === АППЕРКОТ / НОКДАУН: вращение в плече при ЗАФИКСИРОВАННОМ локте ===
# Угол сгиба предплечья (ВНУТРЕННИЙ, 0..PI радиан), который держим всё движение.
# Апперкот - это НЕ замах и НЕ выброс руки вперёд: рука согнута примерно под
# 90-110 градусов, а плечо проворачивается снизу вверх, кулак "зачерпывает"
# подбородок противника.
var _rotary_fixed_elbow:bool = false
var _rotary_elbow_angle:float = 0.0
## РЕДАКТОР~: маркер тащится мышью, IK не двигает его сам, поза НЕ применяется
## к руке (сначала выставляем - потом "ПРИМЕНИТЬ"). Иначе мышь и IK дерутся.
var editor_pose_mode:bool = false

# IK - system~
var Length_Shoulder:float
var Length_Forearm:float
var max_len:float
var Length_Shoulder_squared:float # a*a
var Length_Forearm_squared:float # b*b

# links~
@export var Forearm_node:Node2D
@export var Fist_node:Node2D

# main properties~ for IK~
var flip_elbow:bool = false # Инверсия сгиба локтя (вверх/вниз)
var IK_Vector_angle:float = MIN

## ЗЕРКАЛЬНЫЙ БОКСЁР (правый)~
## Его родитель отражён по X (scale.x = -1), поэтому локальные углы у него
## читаются наоборот: "вперёд" это -X, а +радианы идут вниз.
## Опорная анимация сделана для ЛЕВОГО боксёра -> для зеркального все углы
## конвертируются в his_mirrored_angle(). См. GAMEPLAY_SPEC.md §32.
func get_mirrored() -> bool:
	return get_parent() != null and get_parent().scale.x < 0.0

## Углы НЕ конвертируются: маркер - ребёнок боксёра, поэтому при scale.x = -1
## одинаковый ЛОКАЛЬНЫЙ угол уже даёт зеркальную позу автоматически.
## Настоящая причина "неправильных ударов" справа - перекос МАГНИТУД (см. ниже).
func his_mirrored_angle(param_ref_angle:float) -> float:
	return param_ref_angle

# debug~

# init~
func _ready() -> void:
	#super call~
	super._ready()
	
	is_arm = true # ~ this is the arm~
	
	var global_root_pos:Vector2
	var global_node_pos:Vector2
	
	global_root_pos = body_node.global_position
	global_node_pos = Forearm_node.global_position
	# define shoulder length~
	Length_Shoulder = global_root_pos.distance_to(global_node_pos)
	global_root_pos = Forearm_node.global_position
	global_node_pos = Fist_node.global_position
	# define shoulder length~
	Length_Forearm = global_root_pos.distance_to(global_node_pos)
	
	# flip_elbow - ИСТОРИЧЕСКОЕ имя: true = "обычная" рука, false = зеркало.
	# В solve_2bone_ik больше НЕ используется (там get_mirrored()), оставлен
	# для совместимости со старыми пробами (debug_sandbox.gd).
	flip_elbow = get_parent().scale.x > 0.0
	
	max_len = (Length_Shoulder + Length_Forearm) * 0.999
	Length_Shoulder_squared = Length_Shoulder * Length_Shoulder # a*a
	Length_Forearm_squared = Length_Forearm * Length_Forearm # b*b
	
	solve_2bone_ik()

# process~
func _process(_delta:float) -> void:
	# РЕДАКТОР~: пока тащим маркер мышью - интерполяция не должна его перебивать
	if Drag_Marker_EX_class.editor_drag_enabled:
		# В РЕДАКТОРЕ маркер - просто точка под мышью, никакой IK не перебивает
		is_interpolating = false
		drag_Marker_process()
		queue_redraw()
		return
	
	if is_interpolating:
		# === ОБРАБОТКА ИНТЕРПОЛЯЦИИ ===
		var do_solve:bool = process_interpolation()
		
		# Всегда обновляем IK
		if do_solve:
			solve_2bone_ik()
		
		# Отрисовка
		queue_redraw()
	else:
		if is_active:
			drag_Marker_process()

# utils~
## Instantly place the marker to (magnitude, angle). angle is in RADIANS, BODY space.
## param_magnitude < 0 (MIN) - use full arm length~
func _reset_Marker(param_magnitude:float = -1.0, param_Vector_angle:float = MIN) -> void:
	_interp_Koeff = MAX
	is_interpolating = false
	interpolation_state = IS.NONE
	is_active = true
	
	Vector_angle = param_Vector_angle
	if param_magnitude < MIN:
		magnitude = max_len
	else:
		magnitude = clampf(param_magnitude, abs(Length_Shoulder - Length_Forearm) + 0.1, max_len)
	self.position = get_self_position_by_vec_angle_and_magnitude()
	solve_2bone_ik()
	
	queue_redraw()

## Same as _reset_Marker but without IK~ used only to keep marker in sync with
## a pose that was solved already (drag mode / interpolation)
func _sync_vec_from_position() -> void:
	var angle_to_shoulder:float = body_node.position.angle_to_point(self.position)
	Vector_angle = angle_to_shoulder
	magnitude = self.position.distance_to(body_node.position)

func _solve_self() -> void:
	if _rotary_fixed_elbow:
		# режим "крюк"~: держим локоть, поворачиваем плечо к мыши
		var to_mouse:float = body_node.position.angle_to_point(self.position)
		_rotary_fixed_elbow = false
		Vector_angle = to_mouse
		body_node.rotation = Vector_angle
		magnitude = self.position.distance_to(body_node.position)
		solve_2bone_ik()
		_rotary_fixed_elbow = false
		queue_redraw()
		return
	solve_2bone_ik()
	# для редактора - запоминаем "живые" параметры (в градусах удобнее смотреть)
	queue_redraw()

## Текущий угол кулака в ГРАДУСАХ~ (-180..180) и длина
func get_angle_deg() -> float:
	return rad_to_deg(wrapf(Vector_angle, -PI, PI))

func get_magnitude() -> float:
	return magnitude

func solve_2bone_ik() -> void:
	if _rotary_fixed_elbow:
		# апперкот: углы руки уже выставлены bind_hook_pose()~
		return
	
	# === 1. ЦЕЛЬ В ЛОКАЛЬНЫХ КООРДИНАТАХ (маркер и R_ARM на одном уровне) ===
	var target_local:Vector2 = self.position  # Позиция маркера
	
	# === 2. НАЧАЛО ПЛЕЧА ===
	var origin:Vector2 = body_node.position  # Позиция корня руки
	
	# === 3. ВЕКТОР К ЦЕЛИ И РАССТОЯНИЕ ===
	var to_target:Vector2 = target_local - origin
	var distance:float = to_target.length()
	
	# === 4. ОГРАНИЧЕНИЕ РАССТОЯНИЯ ===
	if distance > max_len:
		distance = max_len
	else:
		var abs_dist:float = abs(Length_Shoulder - Length_Forearm)
		if distance < abs_dist:
			distance = abs_dist + 0.1
	
	# === 5. ЗАКОН КОСИНУСОВ === #var a:float = Length_Shoulder #var b:float = Length_Forearm #var c:float = distance
	
	var dist_squared:float = distance * distance
	var cos_alpha:float = (Length_Shoulder_squared + dist_squared - Length_Forearm_squared) / (2.0 * Length_Shoulder * distance)
	var alpha:float = acos(clamp(cos_alpha, -1.0, 1.0))
	
	var cos_beta:float = (Length_Shoulder_squared + Length_Forearm_squared - dist_squared) / (2.0 * Length_Shoulder * Length_Forearm)
	var beta:float = acos(clamp(cos_beta, -1.0, 1.0))
	
	# === 6. БАЗОВЫЙ УГОЛ НАПРАВЛЕНИЯ НА ЦЕЛЬ ===
	var angle_to_target:float = to_target.angle()
	
	# === 7. ПРИМЕНЕНИЕ УГЛОВ ===
	# ВАЖНО~: у ОБЫЧНОГО боксёра (смотрит вправо, scale.x > 0) локоть уходит ВНИЗ
	# и назад - это ветка "+alpha" с предплечьем "-(PI - beta)"; кулак при этом
	# всё равно попадает в цель (проверено численно). Зеркальный боксёр берёт
	# противоположную ветку. Не путать с "углами" - обе ветки дают одинаковый кулак.
	if get_mirrored():
		body_node.rotation = angle_to_target - alpha
		Forearm_node.rotation = (PI - beta)
	else:
		body_node.rotation = angle_to_target + alpha
		Forearm_node.rotation = -(PI - beta)
	
	# === 8. ПОЗИЦИЯ КУЛАКА (следствие вращений) ===
	# Кулак - статический узел внутри предплечья.
	# Мы НЕ меняем его положение, только вычисляем куда он должен попасть после вращений.
	var elbow_local:Vector2 = origin + Vector2.RIGHT.rotated(body_node.rotation) * Length_Shoulder
	var fist_local:Vector2 = elbow_local + Vector2.RIGHT.rotated(body_node.rotation + Forearm_node.rotation) * Length_Forearm
	
	# Здесь мы просто сравниваем:совпадает ли позиция кулака с позицией маркера?
	# Если нет, значит IK работает корректно и кулак двигается вместе с рукой.
	# КУЛАК НЕ НУЖНО ПЕРЕМЕЩАТЬ, он уже находится в правильной позиции!
	
	# === 9. ОБНОВЛЕНИЕ ПАРАМЕТРОВ МАРКЕРА ===
	var angle_to_shoulder:float = body_node.position.angle_to_point(self.position)
	Vector_angle = angle_to_shoulder
	magnitude = self.position.distance_to(body_node.position)

## Кривая интерполяции~ - ОДНО место, где задаётся форма движения.
## Так мы управляем "рывком": замах должен начинаться плавно и выбрасывать в конце,
## а возврат руки - наоборот, резко стартовать и мягко останавливаться.
func apply_curve(param_Koeff:float) -> float:
	var k:float = clampf(param_Koeff, MIN, MAX)
	match _koeff_multiplyer:
		KOEFF:
			return k * k # плавный разгон -> резкий выброс~
		EXP:
			return k * k * k # ещё злее~
		SMOOTH:
			return k * k * (3.0 - 2.0 * k) # smoothstep~ без рывков на стыках~
		OUT:
			return 1.0 - (1.0 - k) * (1.0 - k) # резкий старт -> плавное торможение~
		_:
			return k # линейно~

## Мгновенно поставить кулак под углом param_angle (направление плечо->кулак),
## сохранив сгиб локтя param_elbow_angle (ВНУТРЕННИЙ угол, 0..180).
## Нужно для апперкота: только так рука остаётся "крюком", а не распрямляется.
func set_pose_with_elbow(param_angle:float, param_elbow_angle:float) -> void:
	is_interpolating = false
	interpolation_state = IS.NONE
	is_active = true
	
	_rotary_fixed_elbow = true
	_rotary_elbow_angle = param_elbow_angle
	
	bind_hook_pose(param_angle) # параметр - в опорной системе~
	solve_2bone_ik()
	queue_redraw()

## Разложить "крюк" по углам~: направление на кулак + угол в плече,
## при котором согнутая рука попадает ровно в это направление.
func bind_hook_pose(param_fist_angle:float) -> void:
	var a:float = Length_Shoulder
	var b:float = Length_Forearm
	var m:float = get_fist_magnitude() # расстояние плечо->кулак при этом сгибе~
	# опорный угол (левая система) -> в локальную систему этого боксёра~
	var local_angle:float = his_mirrored_angle(param_fist_angle)
	Vector_angle = local_angle
	magnitude = m
	
	# угол между "плечо->кулак" и самой костью плеча (теорема косинусов)~
	var cos_alpha:float = (a * a + m * m - b * b) / (2.0 * a * m)
	var alpha:float = acos(clampf(cos_alpha, -1.0, 1.0))
	
	# знак - ТОТ ЖЕ, что в solve_2bone_ik (иначе локоть уедет в другую сторону)
	if get_mirrored():
		body_node.rotation = local_angle - alpha
	else:
		body_node.rotation = local_angle + alpha
	
	Forearm_node.rotation = get_elbow_signed_angle()
	self.position = body_node.position + Vector2.RIGHT.rotated(local_angle) * m

## Сгиб локтя в относительный угол предплечья~ с нужным знаком
func get_elbow_signed_angle() -> float:
	var relative:float = PI - clampf(_rotary_elbow_angle, 0.05, PI - 0.05)
	if get_mirrored():
		relative = -relative # зеркальный боксёр: все углы инвертируются~
	return relative

## Длина от плеча до кулака при ТЕКУЩЕМ сгибе локтя~ (для вращения дугой)
func get_fist_magnitude() -> float:
	var a:float = Length_Shoulder
	var b:float = Length_Forearm
	var ang:float = clampf(_rotary_elbow_angle, 0.05, PI - 0.05)
	var law:float = a * a + b * b - 2.0 * a * b * cos(ang)
	return sqrt(maxf(law, 0.0))

## Вращение в плече по дуге с зафиксированным локтём~ - апперкот.
## param_angle - целевое направление кулака (плечо -> кулак), радианы
func set_IK_rotary_hook(param_angle:float, param_speed:float, param_elbow_angle:float, param_multiplyer:int = NONE) -> void:
	is_active = false
	
	_rotary_fixed_elbow = true
	_rotary_elbow_angle = param_elbow_angle
	magnitude = get_fist_magnitude()
	
	_interp_speed = param_speed
	_koeff_multiplyer = param_multiplyer
	
	if _interp_speed > MIN:
		_Koeff = MIN
		_interp_destination = MAX
	else:
		_Koeff = MAX
		_interp_destination = MIN
	
	_interp_start_angle = Vector_angle
	# угол задаётся В СВОЕЙ системе координат (правая рука = зеркальная дуга,
	# это задаётся в сцене). short-path - чтобы дуга не шла "через низ"~
	_interp_target_angle = _shortest_target(Vector_angle, his_mirrored_angle(param_angle))
	
	interpolation_state = IS.ROTARY_HOOK

## Выбрать ближайший эквивалентный угол~ (чтобы поворот был по короткой дуге)
func _shortest_target(param_from:float, param_to:float) -> float:
	var diff:float = wrapf(param_to - param_from, -PI, PI)
	return param_from + diff
	is_interpolating = true

## Разжать "крюк" обратно в обычную руку~ (после апперкота)
func release_hook() -> void:
	_rotary_fixed_elbow = false

# interpolation~
func set_IK_interpolation(param_magnitude:float, param_angle:float, param_speed:float, param_multiplyer:int = NONE) -> void:
	is_active = false # disable Dragging marker
	
	_interp_speed = param_speed
	_koeff_multiplyer = param_multiplyer # use common~
	
	if _interp_speed > MIN:
		_Koeff = MIN
		_interp_destination = MAX
	else:
		_Koeff = MAX
		_interp_destination = MIN
	
	_interp_start_magnitude = magnitude
	_interp_start_angle = Vector_angle
	_interp_target_magnitude = clampf(param_magnitude, MIN, max_len)
	# ВСЕ позы задаются в ОПОРНОЙ (левой) системе -> конвертация для зеркального~
	_interp_target_angle = his_mirrored_angle(param_angle)
	
	interpolation_state = IS.LINEAR
	is_interpolating = true

func set_IK_interp_rotary(param_angle:float, param_speed:float, param_multiplyer:int = NONE) -> void:
	is_active = false # disable Dragging marker
	
	_interp_speed = param_speed
	_koeff_multiplyer = param_multiplyer # use common~
	
	if _interp_speed > MIN:
		_Koeff = MIN
		_interp_destination = MAX
	else:
		_Koeff = MAX
		_interp_destination = MIN
	
	_interp_start_angle = Vector_angle
	_interp_target_angle = his_mirrored_angle(param_angle) # опорная -> своя~
	
	interpolation_state = IS.ROTATE
	is_interpolating = true

func set_IK_interp_forearm(param_angle:float, param_speed:float, param_multiplyer:int = NONE) -> void:
	is_active = false # disable Dragging marker
	
	_interp_speed = param_speed
	_koeff_multiplyer = param_multiplyer # use common~
	
	if _interp_speed > MIN:
		_Koeff = MIN
		_interp_destination = MAX
	else:
		_Koeff = MAX
		_interp_destination = MIN
	
	_forearm_start_angle = Forearm_node.rotation
	_forearm_target_angle = param_angle
	
	interpolation_state = IS.FOREARM
	is_interpolating = true

func set_IK_jitter(param_speed:float, param_multiplyer:int = NONE) -> void:
	is_active = false # disable Dragging marker
	
	jitter_counter = 0
	jitter_Koeff_dir = -1.0
	jitter_angle_offset = jitter_angle_offset_base # reset decay~
	
	jitter_base_angle = Forearm_node.rotation
	jitter_angle_MIN = jitter_base_angle - jitter_angle_offset
	jitter_angle_MAX = jitter_base_angle# - jitter_angle_offset
	
	_interp_speed = param_speed * jitter_Koeff_dir
	_koeff_multiplyer = param_multiplyer # use common~
	
	if _interp_speed > MIN:
		_Koeff = MIN
		_interp_destination = MAX
	else:
		_Koeff = MAX
		_interp_destination = MIN
	
	interpolation_state = IS.JITTER
	is_interpolating = true

func process_interpolation() -> bool:
	if interpolation_state == IS.NONE:
		return false
	
	_Koeff += _interp_speed
	_Koeff = clampf(_Koeff, MIN, MAX)
	
	match interpolation_state:
		IS.INSTANT:
			# Моментальное перемещение
			magnitude = _interp_target_magnitude
			Vector_angle = _interp_target_angle
			body_node.rotation = Vector_angle
			#Forearm_node.rotation = 0.0
			
			state_is_done()
			
			return true
		
		IS.LINEAR:
			# Плавное изменение магнитуды и угла
			var koeff_multiplyed:float = apply_curve(_Koeff)
			
			magnitude = lerpf(_interp_start_magnitude, _interp_target_magnitude, koeff_multiplyed)
			Vector_angle = lerp_angle(_interp_start_angle, _interp_target_angle, koeff_multiplyed)
			
			self.position = body_node.position + Vector2.RIGHT.rotated(Vector_angle) * magnitude
			
			if _Koeff == _interp_destination:
				state_is_done()
			
			return true
		
		IS.ROTATE:
			# Поворот руки целиком (магнитуда сохраняется)
			var koeff_multiplyed:float = apply_curve(_Koeff)
			
			Vector_angle = lerp_angle(_interp_start_angle, _interp_target_angle, koeff_multiplyed)
			body_node.rotation = Vector_angle
			self.position = body_node.position + Vector2.RIGHT.rotated(Vector_angle) * magnitude
			
			if _Koeff == _interp_destination:
				state_is_done()
			
			return true
		
		IS.ROTARY_HOOK:
			# ВРАЩЕНИЕ В ПЛЕЧЕ, локоть зафиксирован~ апперкот.
			var koeff_rot:float = apply_curve(_Koeff)
			var fist_dir:float = lerp_angle(_interp_start_angle, _interp_target_angle, koeff_rot)
			bind_hook_pose(fist_dir) # кулак идёт по ДУГЕ, магнитуда постоянна~
			
			if _Koeff == _interp_destination:
				state_is_done()
			
			return true
		
		IS.JITTER:
			# Подёргивание - короткие изменения магнитуды и угла
			# Позиция колеблется вокруг базовой
			var koeff_multiplyed:float = apply_curve(_Koeff)
			
			Forearm_node.rotation = lerp_angle(jitter_angle_MIN, jitter_angle_MAX, koeff_multiplyed)
			
			var shoulder_global_pos:Vector2 = body_node.global_position
			var fist_global_pos:Vector2 = Fist_node.global_position
			magnitude = shoulder_global_pos.distance_to(fist_global_pos)
			Vector_angle = shoulder_global_pos.angle_to_point(fist_global_pos)
			self.position = body_node.position + Vector2.RIGHT.rotated(Vector_angle) * magnitude
			
			if _Koeff == _interp_destination:
				# check angle~ if we are in the middle~
				if Forearm_node.rotation == jitter_base_angle: # we are in the middle~
					jitter_counter += 1
					jitter_angle_offset *= jitter_decay # spring - each swing is weaker~
					if jitter_counter == jitter_counter_MAX:
						# stop jitter~
						state_is_done()
					else:
						if _interp_speed > MIN: # > 0
							jitter_angle_MIN = jitter_base_angle
							jitter_angle_MAX = jitter_base_angle + jitter_angle_offset
							_interp_destination = MAX
							_Koeff = MIN
							_interp_speed = abs(_interp_speed) # * -1.0
						else: # < 0
							jitter_angle_MIN = jitter_base_angle - jitter_angle_offset
							jitter_angle_MAX = jitter_base_angle
							_interp_destination = MIN
							_Koeff = MAX
							_interp_speed = abs(_interp_speed) * -1.0
						
				else: # we are in the edge~
					if _interp_speed > MIN: # > 0
						_interp_speed *= -MAX
						jitter_angle_MIN = jitter_base_angle
						jitter_angle_MAX = jitter_base_angle + jitter_angle_offset
						_interp_destination = MIN
						_Koeff = MAX
						_interp_speed = abs(_interp_speed) * -1.0
					else: # < 0
						_interp_speed *= -MAX
						jitter_angle_MIN = jitter_base_angle - jitter_angle_offset
						jitter_angle_MAX = jitter_base_angle
						_interp_destination = MAX
						_Koeff = MIN
						_interp_speed = abs(_interp_speed)# * -1.0
			
			return false
		
		IS.FOREARM:
			# Поворот предплечья без изменения угла плеча
			var koeff_multiplyed:float = apply_curve(_Koeff)
			
			Forearm_node.rotation = lerpf(_forearm_start_angle, _forearm_target_angle, koeff_multiplyed)
			# define marker final position~
			var shoulder_global_pos:Vector2 = body_node.global_position
			var fist_global_pos:Vector2 = Fist_node.global_position
			var global_magnitude:float = shoulder_global_pos.distance_to(fist_global_pos)
			var IK_angle:float = shoulder_global_pos.angle_to_point(fist_global_pos)
			self.position = body_node.position + Vector2.RIGHT.rotated(IK_angle) * global_magnitude
			magnitude = global_magnitude
			Vector_angle = IK_angle
			
			if _Koeff == _interp_destination:
				state_is_done()
			
			return false
	
	return false

func state_is_done() -> void:
	is_interpolating = false
	is_active = true
	
	interpolation_state = IS.NONE

# debug render~
func _draw() -> void:
	if not G.DEBUG_DRAW or not debug_draw:
		return # N - скрыть отладочную отрисовку~
	
	# Получаем глобальные позиции узлов
	var root_global:Vector2 = body_node.global_position
	var elbow_global:Vector2 = Forearm_node.global_position
	var fist_global:Vector2 = Fist_node.global_position
	
	# Преобразуем в локальные координаты маркера (система координат _draw)
	var root_local:Vector2 = to_local(root_global)
	var elbow_local:Vector2 = to_local(elbow_global)
	var fist_local:Vector2 = to_local(fist_global)  # = Vector2.ZERO, так как это мы сами
	
	# === 1. ЛИНИЯ ОТ ПЛЕЧА К ЛОКТЮ ===
	draw_line(root_local, elbow_local, Color.YELLOW, 2.0)
	
	# === 2. ЛИНИЯ ОТ ЛОКТЯ К МАРКЕРУ (кулаку) ===
	draw_line(elbow_local, fist_local, Color.YELLOW, 2.0)
	
	# === 3. КРЕСТЫ ДЛЯ ОТЛАДКИ ===
	_draw_cross(root_local, cross_width, Color.RED, 1.5)
	_draw_cross(elbow_local, cross_width, Color.RED, 1.5)
	
	# === 4. ОБЩАЯ ЛИНИЯ ОТ ТЕЛА (если нужна) ===
	var dest_vec:Vector2 = Vector2.RIGHT.rotated(Vector_angle) * magnitude
	draw_line(-dest_vec, Vector2.ZERO, Color.LAWN_GREEN, 1.5)
	
	# === 5. ГОРЯЧАЯ ТОЧКА (HOT SPOT) ===
	var cont_Color:Color
	var fill_Color:Color
	
	match drag_state:
		CATCH:
			cont_Color = Color.AQUA
			fill_Color = Color.AQUA
			fill_Color.a = 0.5
		OVER:
			cont_Color = Color.ORANGE_RED
			fill_Color = Color.ORANGE
			fill_Color.a = 0.85
		PRESSED:
			cont_Color = Color.ORANGE_RED
			fill_Color = Color.RED
			fill_Color.a = 0.85
		START_DRAG:
			cont_Color = Color.YELLOW
			fill_Color = Color.RED
			fill_Color.a = 0.0
	
	# КРУГЛЫЙ маркер кулака~ (радиус - зона захвата мышью)
	draw_circle(fist_local, Marker_visual_radius, fill_Color, true)
	draw_circle(fist_local, Marker_visual_radius, cont_Color, false, 1.5)
	draw_circle(Vector2.ZERO, Marker_visual_radius * 0.6, cont_Color, false, 1.0)
