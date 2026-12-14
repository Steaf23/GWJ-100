extends Control

var level_idx: int = 0

func _ready() -> void:
	var files = DirAccess.get_files_at("res://levels")
	for file in files:
		if not file.ends_with(".json"):
			continue
		
		add_level(file)


func add_level(file_name: String) -> void:
	level_idx+= 1
	
	var btn = Button.new()
	btn.text = str(level_idx)
	btn.custom_minimum_size = Vector2i(150, 150)
	btn.add_theme_font_size_override("font_size", 48)
	btn.pressed.connect(func(): 
		LevelManager.load_level(file_name))
	%Levels.add_child(btn)
