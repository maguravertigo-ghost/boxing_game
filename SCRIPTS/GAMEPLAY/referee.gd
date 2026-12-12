## Referee screen~ actions and behaviour~
class_name Referee_class
extends Control

# debug~ links to ~ textures~
#@export var Counter_0:CompressedTexture2D # Referee count frames~
#@export var Counter_1:CompressedTexture2D # Referee count frames~
#@export var Done_0:CompressedTexture2D # Referee done frames~
#@export var Done_1:CompressedTexture2D # Referee done frames~

@export var Counter_label:Label # count numbers~
@export var Tap_logo:TextureRect # blinker~

@export var Referee_count_anim:TextureRect # Referee count frames~
@export var Referee_done_anim:TextureRect # Referee count frames~

@export var Progress_BAR:Control # container~
@export var Progress_Body:ColorRect # progress~

# progress`
var MIN:float = 0.0
var MAX:float = 1.0

enum BL{ OFF, FADE_IN, FADE_OUT }
var blackberry_state:int = BL.OFF
enum BL_evt{ OFF, SHOW, HIDE }
var blackberry_event:int = BL_evt.OFF

var _bl_Koeff_:float = MIN
var _bl_speed:float = 0.065

enum type{ COUNT, IS_DONE, OFF }
var referee_type:int = type.COUNT

enum S{ OFF, GET_UP, K_O }
var referee_state:int = S.OFF

enum F{ SWING_FRAME, COUNT_FRAME, SWING_DONE, RELEASE_DONE }
var referee_frame:int = F.SWING_FRAME
var start_frame:int = F.SWING_FRAME
var end_frame:int = F.COUNT_FRAME
var frame_delay:int = 0
var frame_delay_MAX:int = 27
var frame_delay_DONE_MAX:int = 17

var blink_delay:int = 0
var blink_delay_MAX:int = 5

var progress_Koeff:float = MIN
var body_MIN_scale:float = MIN
var body_MAX_scale:float

# counter
var COUNTER:int = 0
var COUNTER_MAX:int = 11
var COUNTER_DONE_MAX:int = 11

var time_delay:int = 0
var time_delay_MAX:int = 61

var Boxer_at_Knockdown:Rigid_Boxer_class

signal hide_all_exept_Referee
signal show_all_exept_Referee
signal event_get_up
signal event_K_O

func _ready() -> void:
	body_MAX_scale = Progress_Body.scale.x
	
	# debug~
	Init_referee(type.OFF) # disable referee ativity~

func Init_referee(param_type:int = type.COUNT) -> void:
	visible = false
	referee_state = S.OFF # needed to exit from referee event~
	
	referee_type = param_type
	if referee_type == type.COUNT:
		Start_Count()
	if referee_type == type.IS_DONE:
		Start_DONE()
	
	if param_type == type.OFF:
		referee_type = param_type
		return
	
	prints("EVENT: next >> Init_referee ()")
	referee_frame = start_frame
	
	blackberry_state = BL.FADE_IN
	blackberry_event = BL_evt.SHOW

func Hide() -> void: # hide referee HUD~
	referee_state = S.OFF
	referee_type = type.OFF
	blackberry_state = BL.OFF
	blackberry_event = BL_evt.OFF
	visible = false

func Start_DONE() -> void:
	Referee_count_anim.visible = false # hide~ elements
	Progress_BAR.visible = false
	Tap_logo.visible = false
	Counter_label.visible = false
	# show~ Referee_done
	Referee_done_anim.visible = true
	Referee_done_anim.texture = G.TEX.Referee_done_0
	
	start_frame = F.SWING_DONE
	end_frame = F.RELEASE_DONE
	
	frame_delay = 0
	COUNTER = 0

func Start_Count() -> void:
	Referee_done_anim.visible = false # hide~ elements
	# show~ Referee_count_anim
	Referee_count_anim.visible = true
	Referee_count_anim.texture = G.TEX.Referee_count_0
	
	Progress_Body.scale.x = MIN # zero progress
	
	Progress_BAR.visible = true
	Tap_logo.visible = true
	Counter_label.visible = true
	Counter_label.text = ""
	COUNTER = 1 # already in 1 second~
	
	blink_delay = 0
	
	Progress_Body.scale.x = MIN
	
	start_frame = F.SWING_FRAME
	end_frame = F.COUNT_FRAME

func _process(_delta: float) -> void:
	if referee_type == type.OFF:
		return
	
	if blackberry_state == BL.OFF:
		pass # continue with referee state machine~
	else:
		# IS FADING~
		match blackberry_state:
			BL.FADE_IN:
				_bl_Koeff_ += _bl_speed # -> to MAX
			BL.FADE_OUT:
				_bl_Koeff_ -= _bl_speed # -> to MIN
		
		_bl_Koeff_ = clampf(_bl_Koeff_, MIN, MAX)
		G.Blackberry_BLACK.modulate.a = lerpf(MIN, MAX, _bl_Koeff_ * _bl_Koeff_)
		
		# end FADING~
		match blackberry_state:
			BL.FADE_IN:
				if _bl_Koeff_ == MAX:
					# depend on blackberry_event~
					if blackberry_event == BL_evt.SHOW: # first - we show referee hud / and hide others~
						hide_all_exept_Referee.emit()
						
						# destroy Kappa~
						if G.KAPPA != null:
							G.KAPPA.queue_free()
							G.KAPPA = null
					else:
						if blackberry_event == BL_evt.HIDE: # second pass~
							show_all_exept_Referee.emit()
							
							# push signal UP~
							if referee_state == S.K_O:
								event_K_O.emit()
							else:
								if referee_state == S.GET_UP:
									event_get_up.emit()
					
					blackberry_state = BL.FADE_OUT
			BL.FADE_OUT:
				if _bl_Koeff_ == MIN:
					# depend on blackberry_event~
					if blackberry_event == BL_evt.SHOW:
						pass # blackberry_event == BL_evt.HIDE
					else:
						if blackberry_event == BL_evt.HIDE: # second pass~
							
							Hide() # end up with referee~
					
					blackberry_state = BL.OFF
		
		return # continiue~
		
	
	# match type:~
	match referee_type:
		type.COUNT:
			# test tapping~
			if Input.is_action_pressed("test"):
				#var current_scale_x:float = Progress_Body.scale.x
				Progress_Body.scale.x += 0.01
				Progress_Body.scale.x = clampf(Progress_Body.scale.x, MIN, MAX)
				if Progress_Body.scale.x == MAX:
					# progress bar is full~ is done~
					Event_perform_Get_Up()
					return # BREAKPOINT~
			
			# blinker~
			if referee_type == type.COUNT:
				blink_delay += 1
				if blink_delay == blink_delay_MAX:
					blink_delay = -1
					Tap_logo.visible = !Tap_logo.visible
			
			# timer~
			time_delay += 1
			if time_delay == time_delay_MAX:
				time_delay = 0
				# tick~
				COUNTER += 1
				if COUNTER == COUNTER_MAX:
					# done~ K.O~
					# counting is done~
					Event_perform_KO()
					return # BREAKPOINT~
				else:
					Counter_label.text = str(COUNTER)
					
					referee_frame += 1
					if referee_frame > end_frame:
						referee_frame = start_frame
					else:
						if referee_frame == end_frame:
							frame_delay = 0
					
					# switch`~
					if referee_frame == start_frame:
						Referee_count_anim.texture = G.TEX.Referee_count_0
					else:
						Referee_count_anim.texture = G.TEX.Referee_count_1
			
			if referee_frame == end_frame:
				frame_delay += 1
				if frame_delay == frame_delay_MAX:
					referee_frame = start_frame
					Referee_count_anim.texture = G.TEX.Referee_count_0
		
		type.IS_DONE:
			frame_delay += 1
			if frame_delay == frame_delay_DONE_MAX:
				frame_delay = 0 # recharge delay~
				
				referee_frame += 1
				if referee_frame > end_frame:
					referee_frame = start_frame
				#else:
					#if referee_frame == end_frame:
						#frame_delay = 0
				if referee_frame == start_frame:
					Referee_done_anim.texture = G.TEX.Referee_done_0
				else:
					Referee_done_anim.texture = G.TEX.Referee_done_1
				
				COUNTER += 1
				if COUNTER == COUNTER_DONE_MAX:
					# animation complete~
					Event_perform_KO()
					return # BREAKPOINT~
		type.OFF:
			pass

func Event_perform_KO() -> void:
	prints("Event_perform_KO !")
	blackberry_state = BL.FADE_IN
	blackberry_event = BL_evt.HIDE
	referee_state = S.K_O

func Event_perform_Get_Up() -> void:
	prints("Event_perform_Get_Up !")
	blackberry_state = BL.FADE_IN
	blackberry_event = BL_evt.HIDE
	referee_state = S.GET_UP
