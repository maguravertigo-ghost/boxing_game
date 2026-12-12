## Поворотный маркер (голова)
class_name Drag_Rotary_class
extends Drag_Marker_class

var body_node_local_pos:Vector2
var self_position:Vector2

func _ready() -> void:
	super._ready()

func _apply_constraints() -> void:
	# get position as base value~
	body_node_local_pos = get_body_node_local_pos() # method here~
	self_position = self.position + half_size_vec
	
	# restrict movement of marker~
	var current_angle_val:float = body_node_local_pos.angle_to_point(self_position)
	current_angle_val = clampf(current_angle_val, MIN_angle + root_body_offset_angle, MAX_angle + root_body_offset_angle)
	var shifted_pos:Vector2 = body_node_local_pos - half_size_vec
	position.x = cos(current_angle_val) * fixed_radius + shifted_pos.x
	position.y = sin(current_angle_val) * fixed_radius + shifted_pos.y

func _move_target() -> void:
	self_position = self.position + half_size_vec
	body_node_local_pos = get_body_node_local_pos() # method here~
	Vector_magnitude = body_node_local_pos.distance_to(self_position)
	Vector_angle = body_node_local_pos.angle_to_point(self_position) - root_body_offset_angle
	
	if is_root_Marker:
		body_node.rotation = Vector_angle - root_body_offset_angle
	else:
		body_node.rotation = Vector_angle# + root_body_offset_angle

# Программный поворот на угол
func _rotate_to_angle(param_angle:float) -> void:
	# conver angle to degrees
	var angle_rad: float = param_angle #deg_to_rad(param_angle)
	angle_rad = clampf(angle_rad, MIN_angle + root_body_offset_angle, MAX_angle + root_body_offset_angle)
	
	# get position as base value~
	body_node_local_pos = get_body_node_local_pos() # method here~
	
	var shifted_pos:Vector2 = body_node_local_pos - half_size_vec
	self.position.x = cos(angle_rad) * fixed_radius + shifted_pos.x
	self.position.y = sin(angle_rad) * fixed_radius + shifted_pos.y
	
	_move_target()
	
	if debug_draw:
		queue_redraw()
