extends Node3D

@export var speed = 1


func _physics_process(_delta: float) -> void:
	var direction = 0
	if Input.is_action_pressed("ui_left"):
		direction += 1
	if Input.is_action_pressed("ui_right"):
		direction -= 1
	
	rotation_degrees.y += direction * speed
