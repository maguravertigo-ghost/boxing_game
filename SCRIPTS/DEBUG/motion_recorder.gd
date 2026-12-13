## MOTION RECORDER~ - запись реального движения боксёра в бою.
##
## Пишет каждый кадр (magnitude, angle) КАЖДОГО маркера + поворот тела.
## Дальше по записи можно:
##   - нарисовать графики (позиция/время) и увидеть рывки глазами
##   - найти кадры, где движение "дёрнулось" (диагностика)
##   - сохранить как эталон и сравнить до/после правок в TUNER
##
## Клавиши (в игре):  F9 - начать/остановить запись,  F10 - записать 1 удар "эталонно"
## Окно TUNER показывает последнюю запись и графики-строки.
class_name MOTION_RECORDER_class
extends Node

const MAX_FRAMES:int = 1200

var is_recording:bool = false
var frames:Array = []      # массив словарей
var tag:String = ""

# ссылки~
var boxer:Rigid_Boxer_class

func _ready() -> void:
	G.MOTION = self
	process_mode = Node.PROCESS_MODE_ALWAYS

func start(param_boxer:Rigid_Boxer_class, param_tag:String = "manual") -> void:
	boxer = param_boxer
	tag = param_tag
	frames.clear()
	is_recording = true

func stop() -> void:
	is_recording = false

func toggle(param_boxer:Rigid_Boxer_class) -> void:
	if is_recording:
		stop()
		prints("MOTION~ запись остановлена, кадров:", frames.size())
	else:
		start(param_boxer)
		prints("MOTION~ запись пошла")

func _input(event:InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F9:
			if G.GAME_MANAGER != null:
				toggle(G.GAME_MANAGER.Boxer_LEFT)
			get_viewport().set_input_as_handled()
		KEY_F10:
			if G.GAME_MANAGER != null:
				start(G.GAME_MANAGER.Boxer_LEFT, "one_punch")
			get_viewport().set_input_as_handled()

func _process(_delta:float) -> void:
	if not is_recording or boxer == null:
		return
	if frames.size() >= MAX_FRAMES:
		stop()
		return
	
	var row:Dictionary = {
		"t": frames.size(),
		"state": boxer.boxer_state,
		"L_arm": boxer.L_ARM_Controller.arm_state,
		"R_arm": boxer.R_ARM_Controller.arm_state,
		"L": _snap(boxer.L_Arm_Marker),
		"R": _snap(boxer.R_Arm_Marker),
		"H": _snap(boxer.Head_Marker),
		"B": _snap(boxer.Body_Marker),
	}
	frames.push_back(row)

## (magnitude, angle) маркера~
func _snap(m:Drag_Marker_EX_class) -> Vector2:
	if m == null:
		return Vector2.ZERO
	return Vector2(snappedf(m.magnitude, 0.01), snappedf(m.Vector_angle, 0.0001))

# ========================================================== сохранение / сравнение
func save_to_json(param_path:String) -> void:
	var f:FileAccess = FileAccess.open(param_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"tag": tag, "frames": frames}, "  "))
	f.close()
	prints("MOTION~ сохранено:", param_path, " кадров:", frames.size())

func load_from_json(param_path:String) -> bool:
	if not FileAccess.file_exists(param_path):
		return false
	var f:FileAccess = FileAccess.open(param_path, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data == null:
		return false
	tag = str(data.get("tag", ""))
	frames = data.get("frames", [])
	return true

## Диагностика рывков~: где изменение угла за кадр резко скачет (визуальный "дёрг")
## Возвращает массив [кадр, скачок_угла_рад] по левой руке.
func find_jerks(param_threshold:float = 0.11) -> Array:
	var res:Array = []
	var prev_d:float = 0.0
	for i in range(1, frames.size()):
		var a:Vector2 = frames[i - 1]["L"]
		var b:Vector2 = frames[i]["L"]
		var d:float = absf(wrapf(b.y - a.y, -PI, PI))
		if d > param_threshold and d > prev_d * 2.2:
			res.push_back([i, snappedf(d, 0.001), frames[i]["state"], frames[i]["L_arm"]])
		prev_d = d
	return res

## Средний шаг движения за кадр~ (метрика "плавности"; меньше - плавнее)
func average_step(param_key:String = "L") -> float:
	if frames.size() < 2:
		return 0.0
	var summ:float = 0.0
	for i in range(1, frames.size()):
		var a:Vector2 = frames[i - 1][param_key]
		var b:Vector2 = frames[i][param_key]
		summ += Vector2(b.x - a.x, wrapf(b.y - a.y, -PI, PI) * a.x).length()
	return summ / float(frames.size() - 1)
