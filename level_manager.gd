extends Node


func load_level(level_name: String) -> void:
	var world: World = preload("res://world.tscn").instantiate()
	world.level = level_name
	get_tree().change_scene_to_node(world)
	
	
func level_select() -> void:
	get_tree().change_scene_to_file("res://level_select.tscn")
