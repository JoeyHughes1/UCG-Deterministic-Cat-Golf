class_name DCGMovingThing
extends Node2D

var autoscroll := Vector2.ZERO

func _physics_process(delta: float) -> void:
	position += autoscroll * delta
