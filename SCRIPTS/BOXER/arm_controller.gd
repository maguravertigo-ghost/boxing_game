## Controller to manage arm states~ left/right arm~
## Pose source of truth: _reset_Marker(vec_magnitude, vec_angle) on Drag_Arm_IK_EX_class
@icon("res://ASSETS/ICONS/icon_controller.png")
class_name ARM_Controller_class
extends Node

@export var Boxer_link:Rigid_Boxer_class

# link to marker~
@export var target_Arm:Drag_Arm_IK_EX_class

# 0 - Left / 1 - Right~
const SIDE_LEFT:int = 0
const SIDE_RIGHT:int = 1
@export_enum("Left", "Right") var arm_side:int = SIDE_LEFT
var is_left:bool:
	get:
		return arm_side == SIDE_LEFT

# params~
enum HS{ BASE, SWING, RELEASE, JITTER, GET_BACK, BLOCK, UPPERCUT, RADIAL, STUN, OFF, KNOCKOUT }
var arm_state:int = HS.BASE

# === ПОЗЫ РУК ===
# Vector2(magnitude, angle_RAD) - в пространстве BODY, отсчёт от узла ARM (плечо)
# пересчитаны из legacy-констант (LA_* / RA_* в rigid_boxer.gd): те были ПОЗИЦИЯМИ,
# а не (mag, angle)! см. tests/dbg_poses2.gd - фула в эталонных точках
@export var vec_base:Vector2 = Vector2(95.9527, -0.360616) # left arm default~ (right arm - in scene)
@export var vec_block:Vector2 = Vector2(69.5128, -0.920477)
@export var vec_swing:Vector2 = Vector2(57.8207, 0.037071)
@export var vec_release:Vector2 = Vector2(177.2951, -0.305497)
## АППЕРКОТ~ - это НЕ отдельная поза-замах, а ДВА угла одного вращения в плече:
## кулак опускается ("зачерпывает" подбородок снизу) и затем проворачивается вверх.
## Vector2(angle_RAD, elbow_angle_RAD): угол кулака + сгиб локтя, который держим.
## Локоть ~110° (чуть больше 90) - рука остаётся крюком, не распрямляется.
@export var vec_windup_uppercut:Vector2 = Vector2(0.994838, 1.919862) # 57° / elbow 110°
@export var vec_release_uppercut:Vector2 = Vector2(-0.296706, 1.919862) # -17° / elbow 110°
## старый формат (magnitude, angle) - оставлен для совместимости и отладки
var uppercut_elbow_angle:float = deg_to_rad(110.0)
## промах апперкота~ - насколько выносит вперёд и вверх (доля jump_force)
var uppercut_miss_dash:float = 120.0
var uppercut_miss_jump:float = 1.35
@export var vec_stun:Vector2 = Vector2(123.8907, 1.125779)

# точность удара - случайное смещение угла release~
var accuracy_MIN_angle:float = deg_to_rad(-5.5)
var accuracy_MAX_angle:float = deg_to_rad(+5.5)

## Кривая фазы~ из TUNER (то, что подбирается по ощущениям в живом бою)
func get_curve(param_key:String) -> int:
	return int(G.TUNER_CURVES.get(param_key, Drag_Marker_EX_class.KOEFF))

# some other params~???

# debug~
var HS_ARM_keys:Array

# init~
func _ready() -> void:
	HS_ARM_keys = HS.keys()

# === ПОЗЫ - мгновенно ===
func to_base() -> void:
	_interrupt()
	arm_state = HS.BASE
	target_Arm._reset_Marker(vec_base.x, vec_base.y)

func to_OFF() -> void:
	arm_state = HS.OFF

func to_KNOCKOUT() -> void:
	arm_state = HS.KNOCKOUT

# === ИНТЕРПОЛЯЦИИ ===
func to_BASE(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.GET_BACK
	target_Arm.release_hook() # апперкот закончился - IK снова свободен~
	target_Arm.set_IK_interpolation(vec_base.x, vec_base.y, param_speed * param_Stamina, get_curve("back_curve"))

func to_SWING(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.SWING
	target_Arm.set_IK_interpolation(vec_swing.x, vec_swing.y, param_speed * param_Stamina, get_curve("swing_curve"))

func to_RELEASE(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.RELEASE
	# release + random angle offset~ (accuracy)
	var final_angle:float = vec_release.y + randf_range(accuracy_MIN_angle, accuracy_MAX_angle)
	target_Arm.set_IK_interpolation(vec_release.x, final_angle, param_speed * param_Stamina, get_curve("release_curve"))

func to_JITTER(param_speed:float) -> void:
	arm_state = HS.JITTER
	target_Arm.set_IK_jitter(param_speed, Drag_Marker_EX_class.NONE)

func to_BLOCK(param_speed:float, param_Stamina:float, param_for_uppercut:bool = false) -> void:
	arm_state = HS.BLOCK
	target_Arm.set_IK_interpolation(vec_block.x, vec_block.y, param_speed * param_Stamina, get_curve("back_curve"))

# UPPERCUT: I - кулак опускается вниз-вперёд ("зачерпываем" подбородок)~
# локоть фиксируется на uppercut_elbow_angle, рука остаётся крюком~
func to_WINDUP_UPPERCUT(param_speed:float, param_Stamina:float) -> void:
	arm_state = HS.UPPERCUT
	target_Arm.set_IK_rotary_hook(vec_windup_uppercut.x, param_speed * param_Stamina, uppercut_elbow_angle, Drag_Marker_EX_class.KOEFF)

# UPPERCUT: II - ПРОВОРОТ В ПЛЕЧЕ снизу вверх~ локоть не меняется,
# кулак идёт по дуге и "вычерпывает" подбородок (то самое вращение под 90°)
func to_RADIAL_UPPERCUT(param_speed:float, param_Stamina:float) -> void:
	arm_state = HS.RADIAL
	target_Arm.set_IK_rotary_hook(vec_release_uppercut.x, param_speed * param_Stamina, uppercut_elbow_angle, Drag_Marker_EX_class.NONE)

func to_STUN(param_speed:float, param_Stamina:float) -> void:
	arm_state = HS.STUN
	target_Arm.set_IK_interpolation(vec_stun.x, vec_stun.y, param_speed * param_Stamina, Drag_Marker_EX_class.KOEFF)

# радиальный поворот в произвольный угол~ (для KO и ручных анимаций)
func to_ANGLE(param_angle:float, param_speed:float, param_multiplyer:int = Drag_Marker_EX_class.NONE) -> void:
	target_Arm.set_IK_interp_rotary(param_angle, param_speed, param_multiplyer)

# прервать любую анимацию и вернуть руку в base~ (например блок поймал удар)
func to_GET_BACK(param_speed:float = 0.0) -> void:
	if param_speed <= 0.0:
		param_speed = Boxer_link.back_limb_anim_speed
	to_BASE(param_speed, Boxer_link.Stamina)

# === QUERY ===
func is_in_base_state() -> bool:
	return arm_state == HS.BASE

func is_punching() -> bool:
	return arm_state == HS.SWING or arm_state == HS.RELEASE or arm_state == HS.UPPERCUT or arm_state == HS.RADIAL or arm_state == HS.JITTER or arm_state == HS.GET_BACK

func is_interpolating() -> bool:
	return target_Arm.is_interpolating

# сброс внутреннего состояния интерполяции~ (без смены позы)
func _interrupt() -> void:
	target_Arm.is_interpolating = false
	target_Arm.interpolation_state = Drag_Arm_IK_EX_class.IS.NONE
	target_Arm.is_active = true

# process~ state machine~
func _process(_delta: float) -> void:
	# === ARM/US - HAND update state-machine ===
	# any punch (CROSS/JAB) has FOUR phases:
	# I  : SWING   - accumulate power in arm - cut hand to elbow~
	# II : RELEASE - throw hand to opponent's head direction [ activate Sensor_Area here / apply physics impulse ]
	# III: JITTER  - short vibration of fist - in case of punch is missed~
	# IV : GET_BACK- return hand to base position~
	# any punch (UPPERCUT) has FOUR phases:
	# I  : UPPERCUT (windup) - marker goes to windup pose~
	# II : RADIAL  - marker ROTATES around shoulder (no calc_radial_move)~
	# III: JITTER  - short vibration of fist~
	# IV : GET_BACK - return hand to base position~

	if arm_state == HS.OFF or arm_state == HS.KNOCKOUT: return # BREAKPOINT - skip~
	if target_Arm == null: return

	match arm_state:
		HS.BASE:
			pass

		HS.SWING: # Замах - окончен~
			if not target_Arm.is_interpolating:
				_on_release_start()
				var release_speed:float = Boxer_link.jab_release_anim_speed if not is_left else Boxer_link.cross_release_anim_speed
				to_RELEASE(release_speed, Boxer_link.Stamina)

		HS.RELEASE: # Выброс - окончен~
			if not target_Arm.is_interpolating:
				_on_punch_landed()
				to_JITTER(0.5)

		HS.JITTER: # Подергивание - окончено~
			if not target_Arm.is_interpolating:
				Boxer_link.Area_Switch(Boxer_link.Area_L_ARM if is_left else Boxer_link.Area_R_ARM, false)
				to_BASE(Boxer_link.back_limb_anim_speed, Boxer_link.Stamina)

		HS.GET_BACK:
			if not target_Arm.is_interpolating:
				arm_state = HS.BASE

		HS.BLOCK:
			pass # держим блок пока не позовут~

		HS.UPPERCUT: # Замах для апперкота - окончен~
			if not target_Arm.is_interpolating:
				_on_release_start()
				Boxer_link.PHYSICS.apply_impulse_custom(Vector2(380.0 * Boxer_link.Boxer_side, -Boxer_link.PHYSICS.jump_uppercut))
				to_RADIAL_UPPERCUT(Boxer_link.uppercut_release_anim_speed, Boxer_link.Stamina)

		HS.RADIAL: # Проворот апперкота - окончен~
			if not target_Arm.is_interpolating:
				_on_punch_landed()
				if not Boxer_link.punch_landed:
					# ПРОМАХ~ - бойца выносит вверх: инерция проворота
					# никуда не ушла, тело "выбрасывает" вслед за рукой~
					Boxer_link.PHYSICS.apply_impulse_custom(Vector2(
						uppercut_miss_dash * Boxer_link.Boxer_side,
						-Boxer_link.PHYSICS.jump_force * uppercut_miss_jump))
				to_JITTER(0.5)

		HS.STUN:
			if not target_Arm.is_interpolating:
				arm_state = HS.OFF

# эффекты при переходе SWING -> RELEASE~
func _on_release_start() -> void:
	Boxer_link.PHYSICS.apply_impulse_custom(Vector2(300.0 * Boxer_link.Boxer_side, -50.0)) # dash forward~
	Boxer_link.Area_Switch(Boxer_link.Area_L_ARM if is_left else Boxer_link.Area_R_ARM, true)
	Boxer_link.change_Stamina(-Boxer_link.Cross_cost if is_left else -Boxer_link.Jab_cost)

# эффекты при попадании/промахе в фазе RELEASE~
func _on_punch_landed() -> void:
	pass

func get_str_state() -> String:
	if HS_ARM_keys.is_empty():
		return str(arm_state)
	return HS_ARM_keys[arm_state]
