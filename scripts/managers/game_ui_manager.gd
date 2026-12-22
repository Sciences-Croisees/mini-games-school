class_name GameUIManager
extends Manager

@export var game_ui_prefab: PackedScene
@export var root_scene: Node

var _game_ui: GameUI


func initialize(game_manager: GameManager):
	super.initialize(game_manager)
	_game_ui = game_ui_prefab.instantiate()
	_game_ui.initialize(game_manager)
	root_scene.add_child(_game_ui)


func show_menu() -> void:
	_game_ui.show()


func show_subjects_menu() -> void:
	_game_ui.show_subjects_menu()


func show_menu_with_completion_popup(year_complete: bool) -> void:
	_game_ui.show()
	_game_ui.show_subject_completion_popup(year_complete)
