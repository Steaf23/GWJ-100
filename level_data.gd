class_name LevelData
extends Resource

@export var ducks: Array[DuckData]


static func from_file(name: String) -> LevelData:
	print("Loading level ", name)
	var file = FileAccess.open("levels/" + name, FileAccess.READ)
	var json = JSON.parse_string(file.get_as_text())
	
	var data = LevelData.new()
	for duck in json:
		data.ducks.append(DuckData.from_json(duck))
	return data
