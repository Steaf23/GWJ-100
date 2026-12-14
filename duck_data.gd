class_name DuckData
extends Resource

enum Type {
	KNIGHT,
	BARD,
	JESTER,
}

@export var is_king: bool = false
@export var type: Type
@export var hint: String = ""
@export var seat: int = 0

static func from_json(json: Dictionary) -> DuckData:
	if not "duck" in json:
		assert(false, "Make sure to add the duck type!")
	if not "seat" in json:
		assert(false, "Make sure to add the seat number!")
	var data = DuckData.new()
	var duck_type: Type
	if json.duck == "knight":
		duck_type = Type.KNIGHT
	elif json.duck == "bard":
		duck_type = Type.BARD
	elif json.duck == "jester":
		duck_type = Type.JESTER
	data.type = duck_type
	data.is_king = json.is_king if "is_king" in json else false
	data.hint = json.get("hint", "")
	data.seat = int(json.seat)
	return data


func has_hint() -> bool:
	return not hint.is_empty()
