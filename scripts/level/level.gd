class_name Level
extends Control

@export var progress_tween_duration := 0.3

@export var mini_game_label: Label
@export var mini_game_container: Control
@export var progress_bar: ProgressBar
@export var crossword_prefab: PackedScene
@export var memo_prefab: PackedScene
@export var crypto_prefab: PackedScene
@export var validate_button: Button
@export var back_button: Button
@export var school_year_label: Label
@export var subject_icon: TextureRect
@export var subject_button: Button
@export var chemistry_texture: Texture2D
@export var physics_texture: Texture2D
@export var biology_texture: Texture2D
@export var generic_subject_texture: Texture2D
@export var coin_counter: CoinCounter
@export var indice_button: Button
@export var rewards_theme: Theme

var level_index: int
var level_data: LevelData
var _game_manager: GameManager
var _mini_game_index := 0
var _mini_game_ui: Control
var _mini_game_kind: String
var _current_mini_game_ui: Node
var _buy_mode := false

func initialize(_level_index: int, _level_data: LevelData, game_manager: GameManager) -> void:
	level_index = _level_index
	level_data = _level_data
	_game_manager = game_manager
	coin_counter.set_coins(_game_manager.game_state.gold_coins)
	_game_manager.game_state.coins_changed.connect(_on_coins_changed)
	indice_button.toggled.connect(_on_indice_toggled)
	_update_context_pill()
	_initialize_mini_game()


func _initialize_mini_game() -> void:
	validate_button.hide()
	validate_button.pressed.connect(_on_validate_button_pressed)
	back_button.pressed.connect(_on_back_button_pressed)
	subject_button.pressed.connect(_on_subject_button_pressed)
	progress_bar.hide()
	progress_bar.value = 0
	if level_data.mini_games.is_empty():
		mini_game_label.text = "Level %d - Aucun mini-jeu" % (level_index + 1)
		return
	_show_current_mini_game()


func _update_context_pill() -> void:
	var game_state := _game_manager.game_state
	var study_level := _game_manager.game_data.study_levels[game_state.current_study_level]
	var school_year := study_level.school_years[game_state.current_school_year]
	var subject := school_year.subjects[game_state.current_subject]
	school_year_label.text = school_year.name
	subject_icon.texture = _subject_icon_for(subject)
	subject_button.tooltip_text = subject.name


func _subject_icon_for(subject: SubjectData) -> Texture2D:
	var normalized_name := LetterNormalizer.base_text(subject.name).to_lower()
	if normalized_name.contains("chim"):
		return chemistry_texture
	if normalized_name.contains("phys"):
		return physics_texture
	if normalized_name.contains("bio"):
		return biology_texture
	return generic_subject_texture


func _show_current_mini_game() -> void:
	for child in mini_game_container.get_children():
		mini_game_container.remove_child(child)
		child.queue_free()
	validate_button.hide()
	progress_bar.value = 0
	var mini_game := level_data.mini_games[_mini_game_index]
	var mini_game_prefab := _prefab_for(mini_game)
	if mini_game_prefab == null:
		mini_game_label.text = "Level %d - %s" % [
			level_index + 1,
			mini_game.get_script().get_global_name(),
		]
		return
	mini_game_label.text = _mini_game_title(mini_game)
	mini_game_label.visible = not mini_game_label.text.is_empty()
	var mini_game_ui := mini_game_prefab.instantiate()
	mini_game_container.add_child(mini_game_ui)
	mini_game_ui.completed.connect(_on_mini_game_completed)
	mini_game_ui.progress_changed.connect(_on_mini_game_progress_changed)
	_current_mini_game_ui = mini_game_ui
	indice_button.visible = mini_game is CrosswordData or mini_game is CryptoData
	_buy_mode = false
	indice_button.set_pressed_no_signal(false)
	if mini_game_ui.has_method("set_buy_mode_enabled"):
		mini_game_ui.call("set_buy_mode_enabled", false)
	if mini_game is CryptoData and mini_game_ui.has_signal("buy_letter_requested"):
		mini_game_ui.connect("buy_letter_requested", _on_buy_letter_requested_crypto)
	elif mini_game is CrosswordData and mini_game_ui.has_signal("buy_letter_requested"):
		mini_game_ui.connect("buy_letter_requested", _on_buy_letter_requested_crossword)
	_refresh_indice_button()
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
		var higher_study_level := _game_manager.game_data.study_levels[
			game_state.current_study_level
		]
		var higher_school_year := higher_study_level.school_years[game_state.current_school_year]
		var higher_subject := higher_school_year.subjects[game_state.current_subject]
		if not higher_subject.display_title.is_empty():
			return higher_subject.display_title
	return mini_game.title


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
	_game_manager.game_state.save_partial_progress(
		level_index,
		_mini_game_kind,
		_mini_game_ui.get_partial_state(),
	)


func _restore_partial_progress() -> void:
	if _mini_game_ui == null or not _mini_game_ui.has_method("restore_partial_state"):
		return
	var saved: Dictionary = _game_manager.game_state.partial_progress(level_index)
	if saved.is_empty():
		return
	var state: Variant = saved.get(SaveFormat.SAVE_STATE_KEY, {})
	if state is Dictionary:
		_mini_game_ui.restore_partial_state(state)


func _on_mini_game_progress_changed(completed_count: int, total_count: int) -> void:
	progress_bar.max_value = total_count
	create_tween().tween_property(progress_bar, "value", completed_count, progress_tween_duration)
	_save_partial_progress()


func _on_mini_game_completed() -> void:
	_game_manager.game_state.reward_mini_game_completed(level_index, _mini_game_index)
	if _mini_game_index + 1 < level_data.mini_games.size():
		validate_button.text = "Jeu suivant"
	else:
		validate_button.text = "Valider le niveau"
	validate_button.show()


func _on_validate_button_pressed() -> void:
	if _mini_game_index + 1 < level_data.mini_games.size():
		_mini_game_index += 1
		_show_current_mini_game()
		return
	var game_state := _game_manager.game_state
	var study_level_index := game_state.current_study_level
	var school_year_index := game_state.current_school_year
	var subject_index := game_state.current_subject
	var was_year_complete := game_state.is_school_year_complete(
		study_level_index,
		school_year_index,
	)
	var was_subject_complete := game_state.is_subject_complete(
		study_level_index,
		school_year_index,
		subject_index,
	)
	game_state.complete_level(level_index)
	if not was_year_complete and game_state.is_school_year_complete(
		study_level_index,
		school_year_index,
	):
		_game_manager.game_ui_manager.show_menu_with_completion_popup(true)
	elif not was_subject_complete and game_state.is_subject_complete(
		study_level_index,
		school_year_index,
		subject_index,
	):
		_game_manager.game_ui_manager.show_menu_with_completion_popup(false)
	else:
		_game_manager.game_ui_manager.show_menu()
	queue_free()


func _on_back_button_pressed() -> void:
	_save_partial_progress()
	_game_manager.game_ui_manager.show_menu()
	queue_free()


func _on_subject_button_pressed() -> void:
	_game_manager.game_ui_manager.show_subjects_menu()
	queue_free()


func _on_coins_changed() -> void:
	coin_counter.set_coins(_game_manager.game_state.gold_coins)
	_refresh_indice_button()


func _refresh_indice_button() -> void:
	indice_button.disabled = (
		not _buy_mode and not _game_manager.game_state.has_coins(_game_manager.game_data.hint_cost)
	)
	if _buy_mode:
		indice_button.modulate = rewards_theme.get_color("indice_button_enabled", "Level")
	elif _game_manager.game_state.has_coins(_game_manager.game_data.hint_cost):
		indice_button.modulate = Color.WHITE
	else:
		indice_button.modulate = rewards_theme.get_color("indice_button_disabled", "Level")


func _on_indice_toggled(pressed: bool) -> void:
	if pressed and not _game_manager.game_state.has_coins(_game_manager.game_data.hint_cost):
		indice_button.set_pressed_no_signal(false)
		coin_counter.shake()
		return
	_buy_mode = pressed
	if _current_mini_game_ui != null and _current_mini_game_ui.has_method("set_buy_mode_enabled"):
		_current_mini_game_ui.call("set_buy_mode_enabled", pressed)
	_refresh_indice_button()


func _on_buy_letter_requested_crypto(character_index: int) -> void:
	if _current_mini_game_ui == null:
		return
	if bool(_current_mini_game_ui.call("is_slot_correctly_filled", character_index)):
		coin_counter.shake()
		return
	if not _game_manager.game_state.try_spend_coins(_game_manager.game_data.hint_cost):
		coin_counter.shake()
		return
	_current_mini_game_ui.call("reveal_slot", character_index)
	_refresh_indice_button()


func _on_buy_letter_requested_crossword(pos: Vector2i) -> void:
	if _current_mini_game_ui == null:
		return
	if bool(_current_mini_game_ui.call("is_cell_correctly_filled", pos)):
		coin_counter.shake()
		return
	if not _game_manager.game_state.try_spend_coins(_game_manager.game_data.hint_cost):
		coin_counter.shake()
		return
	_current_mini_game_ui.call("reveal_letter", pos)
	_refresh_indice_button()
