@tool
class_name PositionSpawner
extends Node

@export var count = 10
@export var radius: float = 20.0
@export var squish_percentage = 0.7
@export_tool_button("D") var run_test: Callable = spawn_positions

func spawn_positions(count_override = -1) -> void:
	var final_count = count if count_override == -1 else count_override
	
	for c in %Positions.get_children():
		c.queue_free()
		
	var distance = TAU / float(final_count)
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	for i in final_count:
		var target_pos = Vector3(sin(distance * i) * radius, 0, cos(distance * i) * squish_percentage * radius)
		var podium = load("res://podium.tscn").instantiate()
		%Positions.add_child(podium)
		podium.owner = owner
		podium.name = "Podium"
		print(target_pos)
		podium.global_position = target_pos	
	
