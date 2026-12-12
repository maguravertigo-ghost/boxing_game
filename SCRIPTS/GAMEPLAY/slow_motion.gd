## Provides slow motion effect~
class_name SLOW_MOTION_class
extends Node

var skip_frames_MAX:int = 0:
	set(value):
		if value == 0:
			process_skip = false
			process_mode = Node.PROCESS_MODE_DISABLED
		else:
			process_skip = true
			process_mode = Node.PROCESS_MODE_INHERIT
		
		skip_frames_MAX = value
		skip_frames = skip_frames_MAX
	get:
		return skip_frames_MAX
var skip_frames_MAX_base:int = 0
var skip_frames_MAX_flash:int = 30
var skip_frames:int = 1#skip_frames_MAX
var _skip_delay:int = 0
var _skip_delay_MAX:int = 5

@export var PROCESS_STACK:Array[Node]
var process_skip:bool = false: # when to skip process~
	set(value):
		process_skip = value
		
		if PROCESS_STACK.size() > 0:
			if process_skip:
				for Node_link:Node in PROCESS_STACK:
					Node_link.process_mode = Node.PROCESS_MODE_DISABLED
			else:
				for Node_link:Node in PROCESS_STACK:
					Node_link.process_mode = Node.PROCESS_MODE_INHERIT
	get:
		return process_skip

var Stun_event:bool = false # Blackberry_WHITE process~
enum { APPEAR, FADE_OUT }
var state:int = APPEAR

var Koeff_:float = G.MAX
var koeff_speed_in:float = 0.045
var koeff_speed_out:float = 0.065

enum S{ COUNT_DELAY, FREE, RECHARGE, DISABLE, OFF }
var delay_state:int = S.DISABLE

func _ready() -> void:
	G.SLOW_MOTION = self # global link~
	
	skip_frames_MAX = 0

func _process(_delta: float) -> void:
	#prints("_process : process_skip = ",process_skip," / skip_frames = ",skip_frames," / skip_frames_MAX = ",skip_frames_MAX)
	
	# flag~ process_skip - is used to skip frames at dependable nodes~
	if delay_state < S.OFF:
		match delay_state:
			S.COUNT_DELAY:
				# count~ interval~ 1 2 3 4 5 -> 0
				_skip_delay += 1
				if _skip_delay == _skip_delay_MAX:
					_skip_delay = 0
						
					delay_state = S.FREE
			
			S.FREE: # one frame we activate skip~ flag~
				process_skip = false
				
				delay_state = S.RECHARGE
				
			S.RECHARGE:
				# count skip frames~
				skip_frames -= 1
				if skip_frames > 0:
					if skip_frames_MAX > skip_frames_MAX_base:
						skip_frames_MAX -= 1
					
					skip_frames = skip_frames_MAX
					
					delay_state = S.COUNT_DELAY
				else: # skip_frames == 0~
					delay_state = S.DISABLE
			S.DISABLE:
				process_skip = false
	
	if Stun_event: # Blackberry WHITE~ FLASH~ STUN
		#prints("Stun_event ~ INN~~")
		match state:
			APPEAR:
				#prints("_process(_delta: INN~~")
				# shrink progress bar
				Koeff_ += koeff_speed_in
				Koeff_ = clampf(Koeff_, G.MIN, G.MAX)
				G.GAME_MANAGER.Blackberry_WHITE.modulate.a = lerpf(G.MIN, G.MAX, Koeff_)
				
				if Koeff_ == G.MAX:
					
					state = FADE_OUT
			
			FADE_OUT:
				# dissappear~ hide alpha~
				Koeff_ -= koeff_speed_out #  *= 0.98 #
				Koeff_ = clampf(Koeff_, G.MIN, G.MAX)
				G.GAME_MANAGER.Blackberry_WHITE.modulate.a = lerpf(G.MIN, G.MAX, Koeff_)
				
				if Koeff_ == G.MIN:
					G.GAME_MANAGER.Blackberry_WHITE.visible = false
					
					Stun_event = false

func perform_Stun_event() -> void:
	Stun_event = true
	Koeff_ = 0.75
	G.GAME_MANAGER.Blackberry_WHITE.visible = true
	G.GAME_MANAGER.Blackberry_WHITE.modulate.a = Koeff_
	
	state = APPEAR # flash~
	
	# process_skip
	skip_frames_MAX = skip_frames_MAX_flash
	skip_frames = skip_frames_MAX
	
	_skip_delay = 0
	
	process_skip = true
	delay_state = S.COUNT_DELAY
	
