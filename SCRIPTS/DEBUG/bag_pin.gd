## Darw for Bag-pin~
class_name BAG_Pin_class
extends StaticBody2D

@export var Spring:DampedSpringJoint2D
@export var Rigid_BAG:RigidBody2D

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	draw_line(Spring.position, Rigid_BAG.position, Color.BLUE, 1.5)
	pass
