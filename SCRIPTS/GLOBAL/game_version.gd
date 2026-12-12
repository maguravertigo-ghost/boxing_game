## Единый источник номера версии игры~
class_name Game_Version_class
extends RefCounted

const VERSION:String = "0.9.0"
const BUILD_TAG:String = "arena"

## "v0.9.0 (arena)" - для лейблов на экране~
static func short() -> String:
	return "v" + VERSION

## "v0.9.0 (arena)" - с тегом ветки~
static func full() -> String:
	return "v" + VERSION + " (" + BUILD_TAG + ")"

## строка для FPS-счётчика~ "FPS: 60 | v0.9.0"
static func fps_line(param_fps:int) -> String:
	return "FPS: %d | %s" % [param_fps, short()]
