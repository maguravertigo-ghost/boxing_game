## HUD to change Game Settings~
class_name Settings_HUD_class
extends Base_HUD_class

@export var Music_switch_bttn:Simple_Button_class
@export var Sounds_switch_bttn:Simple_Button_class
@export var ALL_switch_bttn:Simple_Button_class

@export var Go_Home_bttn:Simple_Button_class

func _Enable_HUD(param_is_enabled:bool) -> void:
	# When HUD is enabled~
	if param_is_enabled:
		# define condition of SOUND_ENGINE
		var music_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Music_muted()
		var sfx_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Sfx_muted()
		var all_is_muted:bool = (music_is_muted == true and sfx_is_muted == true)
		
		Music_switch_bttn.switch_Toggled(music_is_muted)
		Sounds_switch_bttn.switch_Toggled(sfx_is_muted)
		ALL_switch_bttn.switch_Toggled(all_is_muted)
		
		toggle_signal(Music_switch_bttn, Switch_MUSIC)
		toggle_signal(Sounds_switch_bttn, Switch_SOUND)
		toggle_signal(ALL_switch_bttn, Switch_ALL)
		
		connect_signal(Go_Home_bttn, Go_Home)
	else:
		Reinit_Buttons()
		
		untoggle_signal(Music_switch_bttn, Switch_MUSIC)
		untoggle_signal(Sounds_switch_bttn, Switch_SOUND)
		untoggle_signal(ALL_switch_bttn, Switch_ALL)
		
		disconnect_signal(Go_Home_bttn, Go_Home)

func Switch_ALL() -> void:
	prints("Settings_HUD_class ::: Switch_ALL()")
	var music_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Music_muted()
	var sfx_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Sfx_muted()
	var all_is_muted:bool = (music_is_muted == true and sfx_is_muted == true)
	all_is_muted = !all_is_muted
	
	G.SOUND_ENGINE.mute_Music(all_is_muted)
	G.SOUND_ENGINE.mute_Sfx(all_is_muted)
	
	Music_switch_bttn.switch_Toggled(all_is_muted)
	Sounds_switch_bttn.switch_Toggled(all_is_muted)
	ALL_switch_bttn.switch_Toggled(all_is_muted)
	
	prints("Music vol: ", str(G.SOUND_ENGINE.VOLUME.music_loop))
	prints("Sfx vol: ", str(G.SOUND_ENGINE.VOLUME.sound_effects))

func Switch_MUSIC() -> void:
	prints("Settings_HUD_class ::: Switch_MUSIC()")
	var music_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Music_muted()
	music_is_muted = !music_is_muted
	G.SOUND_ENGINE.mute_Music(music_is_muted)
	
	prints("Sfx vol: ", str(G.SOUND_ENGINE.VOLUME.music_loop))
	
	var sfx_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Sfx_muted()
	fix_ALL_switch_bttn(music_is_muted, sfx_is_muted)

func Switch_SOUND() -> void:
	prints("Settings_HUD_class ::: Switch_SOUND()")
	var sfx_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Sfx_muted()
	sfx_is_muted = !sfx_is_muted
	G.SOUND_ENGINE.mute_Sfx(sfx_is_muted)
	
	prints("Music vol: ", str(G.SOUND_ENGINE.VOLUME.sound_effects))
	
	var music_is_muted:bool = G.SOUND_ENGINE.VOLUME.is_Music_muted()
	fix_ALL_switch_bttn(music_is_muted, sfx_is_muted)

func fix_ALL_switch_bttn(param_music_is_muted:bool, param_sfx_is_muted:bool) -> void:
	var all_is_muted:bool = (param_music_is_muted == true and param_sfx_is_muted == true)
	ALL_switch_bttn.switch_Toggled(all_is_muted)

func Go_Home() -> void:
	prints("Settings_HUD_class :action: Go_Home()")
	G.GAME_MANAGER.HUD_Switch(GAME_MANAGER_class.MAIN_MENU)
