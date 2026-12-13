extends Node3D


var is_day = false


func _on_button_pressed() -> void:
	is_day = not is_day
	if is_day:
		move_ducks_to_podium()
		$TimeTransition.play("day")
	else:
		$TimeTransition.play("night")
		
		
func move_ducks_to_podium() -> void:
	for duck in $Ducks.get_children():
		duck.go_to_podium()
