## Controls for Player ONE - P1
class_name FLAGS_P1_class
extends FLAGS_Solver_class

#var id_:int = randi_range(0,100)
#var exibition_mode:bool = !false

enum { WAIT, PERFORM_ACTION }
var state:int = WAIT

var delay:int = 60

func _process(_delta: float) -> void:
	#prints("id_ : ",id_)
	if exibition_mode:
		match state:
			WAIT:
				# count delay~
				if delay > 0:
					delay -= 1
				else:
					# delay done~
					delay = randi_range(60,120)
					
					state = PERFORM_ACTION
			PERFORM_ACTION:
				var action_index:int = randi_range(0,2)
				CROSS = false
				JAB = false
				UPPERCUT = false
				match action_index:
					0: # CROSS
						CROSS = true
					1: # JAB
						JAB = true
					2: # UPPERCUT
						UPPERCUT = true
		
		Boxer_link.PHYSICS.velocity.x = 0.0
		
		return
	
	# flags~
	if Input.is_action_pressed("ui_left"): # BLOCK~
		BLOCK = true
	else:
		BLOCK = false
	
	if Input.is_action_pressed("ui_right"): # CROSS~
		CROSS = true
	else:
		CROSS = false
	
	if Input.is_action_pressed("ui_down"): # JAB~
		JAB = true
	else:
		JAB = false
	
	if Input.is_action_pressed("ui_up"): # uppercut~
		UPPERCUT = true
	else:
		UPPERCUT = false
	
