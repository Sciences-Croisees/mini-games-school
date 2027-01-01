class_name SubjectData
extends Resource

@export var name: String = ""
@export var category_name: String = ""
@export var display_title: String = ""
@export var icon: Texture2D
@export var levels: Array[LevelData] = []

func has_levels() -> bool:
	return not levels.is_empty()
