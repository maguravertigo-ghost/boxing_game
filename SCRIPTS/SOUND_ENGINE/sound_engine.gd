## Sound / SFX manager~
class_name SOUND_ENGINE_class
extends Node

var MIN:float = 0.0
var MAX:float = 1.0

var VOLUME:Volume_class
class Volume_class:
	var music_loop:float
	var sound_effects:float
	
	func is_Music_muted() -> bool:
		if music_loop == 0.0:
			return true
		return false
	
	func is_Sfx_muted() -> bool:
		if sound_effects == 0.0:
			return true
		return false

func _ready() -> void:
	G.SOUND_ENGINE = self # hyperlink~
	
	VOLUME = Volume_class.new()
	# first init~
	VOLUME.music_loop = MAX
	VOLUME.sound_effects = MAX

func mute_Music(param_flag:bool) -> void:
	if param_flag:
		VOLUME.music_loop = MIN
	else:
		VOLUME.music_loop = MAX

func mute_Sfx(param_flag:bool) -> void:
	if param_flag:
		VOLUME.sound_effects = MIN
	else:
		VOLUME.sound_effects = MAX

func mute_All(param_flag:bool) -> void:
	if param_flag:
		mute_Music(true)
		mute_Sfx(true)
	else:
		mute_Music(false)
		mute_Sfx(false)
