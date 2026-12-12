## Controls for AI - CPU - 
class_name FLAGS_AI_class
extends FLAGS_Solver_class


func _process(_delta: float) -> void:
	# flags~
	if Input.is_action_pressed("A_action"): # BLOCK~
		BLOCK = true
	else:
		BLOCK = false
	
	if Input.is_action_pressed("D_action"): # CROSS~
		CROSS = true
	else:
		CROSS = false
	
	if Input.is_action_pressed("S_action"): # JAB~
		JAB = true
	else:
		JAB = false
	
	if Input.is_action_pressed("W_action"): # uppercut~
		UPPERCUT = true
	else:
		UPPERCUT = false
