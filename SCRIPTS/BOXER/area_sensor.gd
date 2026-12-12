## Area2D Sensor~ to resolve hit - collisions~
class_name Area_Sensor_class
extends Area2D

@export var Boxer_link:Rigid_Boxer_class
@export var is_arm:bool = false
@export_enum("None", "Left", "Right") var arm_type:int = G.ARM.NONE

var HOT_spot:CollisionShape2D

var Boxer_side:int
var is_enabled:bool = false

func _ready() -> void:
	HOT_spot = get_child(0) as CollisionShape2D
