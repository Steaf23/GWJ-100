class_name Duck
extends Node3D

signal finished_move_podium()

@export var desired_podium: Podium = null
@export var movement_speed: float = 4.0
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
var physics_delta: float

var move_onto_podium: bool = false
var data: DuckData = null

func _ready() -> void:
	%Outline.visible = false


func _process(_delta: float) -> void:
	$MarginContainer/TextureRect.position = screen_pos()
	
	var next_pos = navigation_agent.get_next_path_position()
	next_pos.y = global_position.y
	if next_pos != global_position:
		look_at(next_pos)


func go_to_podium() -> void:
	navigation_agent.target_position = desired_podium.global_position


func _physics_process(delta: float) -> void:
	if move_onto_podium:
		global_position = global_position.move_toward(desired_podium.global_position + Vector3(0, 0.2, 0), delta)
		if desired_podium.global_position.distance_to(global_position) < 0.01:
			move_onto_podium = false
			finished_move_podium.emit()
		
	# Save the delta for use in _on_velocity_computed.
	physics_delta = delta
	# Do not query when the map has never synchronized and is empty.
	if NavigationServer3D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return
	if navigation_agent.is_navigation_finished():
		return

	var next_path_position: Vector3 = navigation_agent.get_next_path_position()
	var new_velocity: Vector3 = global_position.direction_to(next_path_position) * movement_speed
	if navigation_agent.avoidance_enabled:
		navigation_agent.set_velocity(new_velocity)
	else:
		_on_velocity_computed(new_velocity)


func screen_pos() -> Vector2i:
	return get_viewport().get_camera_3d().unproject_position(global_position)


func _on_mouse_entered() -> void:
	%Outline.visible = true


func _on_mouse_exited() -> void:
	%Outline.visible = false


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	global_position = global_position.move_toward(global_position + safe_velocity, physics_delta)


func _on_navigation_agent_3d_navigation_finished() -> void:
	move_onto_podium = true
