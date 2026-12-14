class_name World
extends Node3D

var level: String = "test.json"

var is_day = false:
	set(value):
		is_day = value
		if is_day:
			move_ducks_to_podium()
			$TimeTransition.play("day")
			for duck in %Ducks.get_children():
				duck.selected = false
		else:
			# FIXME: remove temp code
			get_tree().reload_current_scene()
			$TimeTransition.play("night")
		
		%TextContainer.visible = not is_day

var duck_spawns: Array[Vector3] = []
var king: Duck = null


#FIXME: remove temp code
func _ready() -> void:
	load_level(LevelData.from_file(level))
	

func load_level(level: LevelData) -> void:
	for c in %Ducks.get_children():
		c.queue_free()
	
	var count = level.ducks.size()
	$PodiumSpawner.spawn_positions(count)
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	reset_duck_spawns()
	
	king = null
	for duck in level.ducks:
		var duck_scn = add_duck(duck)
		if duck.is_king:
			if king:
				assert(false, "Found more than 1 king in the level file")
			king = duck_scn
	if not king:
		assert(false, "There has to be a single king, but none were found in the level file!")


func reset_duck_spawns() -> void:
	duck_spawns.clear()
	for spawn in %SpawnPositions.get_children():
		duck_spawns.append(spawn.global_position)
	duck_spawns.shuffle()


func add_duck(data: DuckData) -> Duck:
	var duck_podium = %Positions.get_child(data.seat)
	var spawn = Vector3.ZERO
	if data.has_hint():
		spawn = duck_spawns.pop_back()
		if not spawn:
			assert(false)
	else:
		#TODO: determine if duck should spawn on it's seat if it doesnt have a hint.
		spawn = duck_podium.global_position
		
	var duck: Duck = preload("res://duck.tscn").instantiate()
	duck.desired_podium = duck_podium
	duck.data = data
	duck.pre_select_duck.connect(_on_duck_select.bind(duck))
	%Ducks.add_child(duck)
	duck.global_position = spawn
	
	return duck


func _on_duck_select(duck: Duck) -> void:
	if is_day:
		return
		
	for d in %Ducks.get_children():
		d.selected = false
	
	duck.selected = true
	%SpeechBubble.set_text(duck.data.hint)
	
		
func move_ducks_to_podium() -> void:
	for duck in $Ducks.get_children():
		duck.go_to_podium()


func _on_pass_time_pressed() -> void:
	is_day = not is_day
	
	
func _on_menu_button_pressed() -> void:
	LevelManager.level_select()
