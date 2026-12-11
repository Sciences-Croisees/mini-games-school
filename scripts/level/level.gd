class_name Level
extends Control

@export var mini_game_label: Label
@export var mini_game_container: Control
@export var progress_bar: ProgressBar
@export var crossword_prefab: PackedScene
@export var memo_prefab: PackedScene
@export var crypto_prefab: PackedScene
@export var validate_button: Button
@export var back_button: Button

const PROGRESS_TWEEN_DURATION := 0.3
const TITLE_MIN_FONT_SIZE := 18
const TITLE_SIDE_MARGIN := 16.0

var level_index: int
var level_data: LevelData
var _game_manager: GameManager
var _mini_game_index := 0
var _title_font_size: int
var _mini_game_ui: Control
var _mini_game_kind: String

func initialize(_level_index: int, _level_data: LevelData, game_manager: GameManager) -> void:
	level_index = _level_index
	level_data = _level_data
	_game_manager = game_manager
	_title_font_size = mini_game_label.get_theme_font_size("font_size")
	mini_game_label.resized.connect(_fit_title)
	_initialize_mini_game()
	_fit_title()

func _fit_title() -> void:
	var available_width := mini_game_label.size.x - TITLE_SIDE_MARGIN
	if available_width <= 0.0:
		return
	var font := mini_game_label.get_theme_font("font")
	var font_size := _title_font_size
	while font_size > TITLE_MIN_FONT_SIZE and font.get_string_size(mini_game_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available_width:
		font_size -= 1
	mini_game_label.add_theme_font_size_override("font_size", font_size)

func _initialize_mini_game() -> void:
	validate_button.hide()
	validate_button.pressed.connect(_on_validate_button_pressed)
	back_button.pressed.connect(_on_back_button_pressed)
	progress_bar.hide()
	progress_bar.value = 0
	if level_data.mini_games.is_empty():
		mini_game_label.text = "Level %d - Aucun mini-jeu" % (level_index + 1)
		return
	_show_current_mini_game()

func _show_current_mini_game() -> void:
	for child in mini_game_container.get_children():
		mini_game_container.remove_child(child)
		child.queue_free()
	validate_button.hide()
	progress_bar.value = 0
	var mini_game := level_data.mini_games[_mini_game_index]
	var mini_game_prefab := _prefab_for(mini_game)
	if mini_game_prefab == null:
		mini_game_label.text = "Level %d - %s" % [level_index + 1, mini_game.get_script().get_global_name()]
		return
	mini_game_label.text = _mini_game_title(mini_game)
	mini_game_label.visible = not mini_game_label.text.is_empty()
	var mini_game_ui := mini_game_prefab.instantiate()
	mini_game_container.add_child(mini_game_ui)
	mini_game_ui.completed.connect(_on_mini_game_completed)
	mini_game_ui.progress_changed.connect(_on_mini_game_progress_changed)
	progress_bar.show()
	_mini_game_ui = mini_game_ui
	_mini_game_kind = _kind_of(mini_game)
	mini_game_ui.initialize(mini_game)
	_restore_partial_progress()
	if DebugHelper.instance != null:
		DebugHelper.instance.bind(mini_game_ui, self)

func _mini_game_title(mini_game: MiniGameData) -> String:
	var game_state := _game_manager.game_state
	if game_state.current_study_level == 2:
		var higher_subject := _game_manager.game_data.study_levels[game_state.current_study_level].school_years[game_state.current_school_year].subjects[game_state.current_subject]
		if not higher_subject.display_title.is_empty():
			return higher_subject.display_title
	var study_level := _game_manager.game_data.study_levels[game_state.current_study_level]
	var school_year := study_level.school_years[game_state.current_school_year]
	var subject := school_year.subjects[game_state.current_subject]
	var title_parts := PackedStringArray()
	for title_part in [study_level.name, school_year.name, subject.name, mini_game.title]:
		if not title_part.is_empty():
			title_parts.append(title_part)
	return " - ".join(title_parts)

func validate() -> void:
	_on_validate_button_pressed()

func _prefab_for(mini_game: MiniGameData) -> PackedScene:
	if mini_game is CrosswordData:
		return crossword_prefab
	if mini_game is MemoData:
		return memo_prefab
	if mini_game is CryptoData:
		return crypto_prefab
	return null

func _kind_of(mini_game: MiniGameData) -> String:
	if mini_game is CrosswordData:
		return "crossword"
	if mini_game is MemoData:
		return "memo"
	if mini_game is CryptoData:
		return "crypto"
	return ""

func _save_partial_progress() -> void:
	if _mini_game_ui == null or not _mini_game_ui.has_method("get_partial_state"):
		return
	_game_manager.game_state.save_partial_progress(level_index, _mini_game_kind, _mini_game_ui.get_partial_state())

func _restore_partial_progress() -> void:
	if _mini_game_ui == null or not _mini_game_ui.has_method("restore_partial_state"):
		return
	var saved: Dictionary = _game_manager.game_state.partial_progress(level_index)
	if saved.is_empty():
		return
	var state: Variant = saved.get(GameState.SAVE_STATE_KEY, {})
	if state is Dictionary:
		_mini_game_ui.restore_partial_state(state)

func _on_mini_game_progress_changed(completed_count: int, total_count: int) -> void:
	progress_bar.max_value = total_count
	create_tween().tween_property(progress_bar, "value", completed_count, PROGRESS_TWEEN_DURATION)
	_save_partial_progress()

func _on_mini_game_completed() -> void:
	validate_button.text = "Jeu suivant" if _mini_game_index + 1 < level_data.mini_games.size() else "Valider le niveau"
	validate_button.show()

func _on_validate_button_pressed() -> void:
	if _mini_game_index + 1 < level_data.mini_games.size():
		_mini_game_index += 1
		_show_current_mini_game()
		return
	_game_manager.game_state.complete_level(level_index)
	_game_manager.game_ui_manager.show_menu()
	queue_free()

func _on_back_button_pressed() -> void:
	_save_partial_progress()
	_game_manager.game_ui_manager.show_menu()
	queue_free()
