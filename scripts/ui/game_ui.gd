class_name GameUI
extends Control

const STUDY_LEVEL_BUTTON_MIN_SIZE := Vector2(360, 90)
const STUDY_LEVEL_BUTTON_FONT_SIZE := 40
const HIGHER_BUTTON_MIN_SIZE := Vector2(500, 120)
const HIGHER_BUTTON_FONT_SIZE := 24
const STUDY_LEVEL_PROGRESS_HEIGHT := 28
const STUDY_LEVEL_ENTRY_SEPARATION := 8
const SCHOOL_YEAR_BUTTON_MIN_SIZE := Vector2(200, 90)
const SUBJECT_PROGRESS_HEIGHT := 22
const PROGRESS_FILL_COLOR := Color(0.35, 0.65, 1.0)
const PROGRESS_COMPLETE_COLOR := Color(0.3, 0.8, 0.4)
const PROGRESS_BACKGROUND_COLOR := Color(0.08, 0.12, 0.22, 0.65)
const BADGE_OFFSET_LEFT := -44.0
const BADGE_OFFSET_TOP := 8.0
const BADGE_OFFSET_RIGHT := -8.0
const BADGE_OFFSET_BOTTOM := 44.0
const COMPLETION_DIM_COLOR := Color(0, 0, 0, 0.45)
const COMPLETION_PANEL_COLOR := Color(0.1, 0.14, 0.22, 0.95)
const COMPLETION_PANEL_BORDER_COLOR := Color(1, 1, 1, 0.6)
const COMPLETION_PANEL_BORDER_WIDTH := 2
const COMPLETION_PANEL_CORNER_RADIUS := 24
const COMPLETION_PANEL_MARGIN_X := 36.0
const COMPLETION_PANEL_MARGIN_Y := 24.0
const COMPLETION_PANEL_MIN_WIDTH := 430
const COMPLETION_CONTENT_SEPARATION := 16
const COMPLETION_TITLE_TEXT := "BRAVO !"
const COMPLETION_TITLE_FONT_SIZE := 72
const COMPLETION_MESSAGE_MIN_WIDTH := 380
const COMPLETION_MESSAGE_FONT_SIZE := 30
const COMPLETION_YEAR_MESSAGE := "Tu as terminé tous les niveaux de cette année !"
const COMPLETION_SUBJECT_MESSAGE := (
	"Tu as terminé tous les niveaux de cette matière " + "pour cette année !"
)
const COMPLETION_CONTINUE_TEXT := "Continuer"
const COMPLETION_BUTTON_MIN_SIZE := Vector2(260, 64)
const COMPLETION_BUTTON_FONT_SIZE := 32
const TITLE_POP_SCALE := 1.25
const TITLE_POP_COLOR := Color(1.5, 1.9, 1.5)
const CONFETTI_FRACTIONS: Array[float] = [0.25, 0.5, 0.75]
const CONFETTI_HEIGHT_FRACTION := 0.35
const HIGHER_PROGRESS_VIEWPORT_MARGIN := 40.0
const COMING_SOON_TEXT := "Bientôt disponible"
const COMING_SOON_FONT_SIZE := 24
const COMING_SOON_COLOR := Color(1.0, 1.0, 1.0, 0.7)

@export var menu_start: MenuStartUI
@export var menu_study_levels: MenuStudyLevelsUI
@export var menu_school_years: MenuSchoolYearsUI
@export var menu_subjects: MenuSubjectsUI
@export var menu_levels: MenuLevelsUI
@export var menu_credits: MenuCreditsUI
@export var cards_menu: CardsUI
@export var button_level_prefab: PackedScene

var _game_manager: GameManager
var _level_buttons: Array[ButtonLevelUI] = []
var _study_level_progress_bars: Array[ProgressBar] = []
var _study_level_badges: Array[CheckBadge] = []
var _school_year_badges: Dictionary = {}
var _subject_progress_bars: Dictionary = {}
var _subject_badges: Dictionary = {}
var _higher_topic_progress_bar: ProgressBar
var _higher_topic_badge: CheckBadge
var _completion_popup: ColorRect
var _completion_panel: PanelContainer
var _completion_title_label: Label
var _completion_message_label: Label
var _is_higher_navigation := false
var _higher_category_index := 0


func initialize(game_manager: GameManager) -> void:
	_game_manager = game_manager
	menu_study_levels.hide()
	menu_school_years.hide()
	menu_subjects.hide()
	menu_levels.hide()
	menu_credits.hide()
	cards_menu.hide()
	menu_start.play_pressed.connect(_on_play_button_pressed)
	menu_start.cards_pressed.connect(_on_cards_pressed)
	cards_menu.back_pressed.connect(_on_cards_back_pressed)
	cards_menu.initialize(_game_manager)
	menu_start.credits_pressed.connect(_on_credits_button_pressed)
	menu_study_levels.back_pressed.connect(_on_menu_study_levels_back)
	menu_school_years.back_pressed.connect(_on_menu_school_years_back)
	menu_subjects.back_pressed.connect(_on_menu_subjects_back)
	menu_levels.back_pressed.connect(_on_menu_levels_back)
	menu_credits.back_pressed.connect(_on_menu_credits_back)
	_game_manager.game_state.level_unlocked.connect(
		_on_level_unlocked
	)
	_game_manager.game_state.current_level_changed.connect(_on_current_level_changed)
	_game_manager.game_state.all_levels_unlocked.connect(_on_all_levels_unlocked)
	_game_manager.game_state.coins_changed.connect(_on_coins_changed)
	menu_start.set_coins(_game_manager.game_state.gold_coins)
	_game_manager.game_state.progress_changed.connect(_refresh_level_completion_feedback)
	_populate_study_levels()


func _on_coins_changed() -> void:
	menu_start.set_coins(_game_manager.game_state.gold_coins)


func _populate_study_levels() -> void:
	var study_levels := _game_manager.game_data.study_levels
	for study_level_index in study_levels.size():
		var study_level := study_levels[study_level_index]
		var entry := _create_choice_entry(
			study_level.name,
			STUDY_LEVEL_BUTTON_MIN_SIZE,
			study_level.has_levels(),
			_on_study_level_selected.bind(study_level_index),
		)
		var progress_bar := _make_progress_bar(
			STUDY_LEVEL_BUTTON_MIN_SIZE.x,
			STUDY_LEVEL_PROGRESS_HEIGHT,
		)

		entry.add_child(progress_bar)
		_study_level_progress_bars.append(progress_bar)
		_study_level_badges.append(_add_check_badge(entry.get_child(0) as Button))
		menu_study_levels.buttons_container.add_child(entry)


func _show_study_levels_menu() -> void:
	var game_state := _game_manager.game_state
	for study_level_index in _study_level_progress_bars.size():
		var progress_bar := _study_level_progress_bars[study_level_index]
		var completed_level_count := game_state.completed_level_count(study_level_index)
		progress_bar.max_value = maxi(1, game_state.level_count(study_level_index))
		progress_bar.value = completed_level_count
		progress_bar.visible = true
		var is_complete := game_state.is_study_level_complete(study_level_index)
		_apply_progress_complete_style(progress_bar, is_complete)
		_study_level_badges[study_level_index].visible = is_complete
	menu_study_levels.show()


func _populate_school_years(study_level_index: int) -> void:
	for child in menu_school_years.buttons_container.get_children():
		child.queue_free()
	menu_school_years.buttons_container.columns = 2
	var study_level := _game_manager.game_data.study_levels[study_level_index]
	menu_school_years.title_label.text = study_level.name
	var school_years := study_level.school_years
	_school_year_badges.clear()
	for school_year_index in school_years.size():
		var school_year := school_years[school_year_index]
		var entry := _create_choice_entry(
			school_year.name,
			SCHOOL_YEAR_BUTTON_MIN_SIZE,
			school_year.has_levels(),
			_on_school_year_selected.bind(school_year_index),
		)
		var badge := _add_check_badge(entry.get_child(0) as Button)
		badge.visible = _game_manager.game_state.is_school_year_complete(
			study_level_index,
			school_year_index,
		)
		_school_year_badges[school_year_index] = badge

		menu_school_years.buttons_container.add_child(entry)


func _populate_subjects() -> void:
	for child in menu_subjects.buttons_container.get_children():
		child.queue_free()
	var game_state := _game_manager.game_state
	var study_level := _game_manager.game_data.study_levels[game_state.current_study_level]
	var school_year := study_level.school_years[game_state.current_school_year]
	menu_subjects.title_label.text = "%s - %s" % [study_level.name, school_year.name]
	var subjects := school_year.subjects
	_subject_progress_bars.clear()
	_subject_badges.clear()
	for subject_index in subjects.size():
		var subject := subjects[subject_index]
		var entry := _create_choice_entry(
			subject.name,
			STUDY_LEVEL_BUTTON_MIN_SIZE,
			subject.has_levels(),
			_on_subject_selected.bind(subject_index),
		)
		var progress_bar := _make_progress_bar(
			STUDY_LEVEL_BUTTON_MIN_SIZE.x,
			SUBJECT_PROGRESS_HEIGHT,
		)
		entry.add_child(progress_bar)
		_subject_progress_bars[subject_index] = progress_bar
		_subject_badges[subject_index] = _add_check_badge(entry.get_child(0) as Button)

		menu_subjects.buttons_container.add_child(entry)
	_refresh_subject_progress()


func _create_choice_entry(
	button_text: String,
	minimum_size: Vector2,
	is_available: bool,
	on_pressed: Callable,
	font_size: int = STUDY_LEVEL_BUTTON_FONT_SIZE,
) -> VBoxContainer:
	var entry := VBoxContainer.new()
	entry.add_theme_constant_override("separation", STUDY_LEVEL_ENTRY_SEPARATION)
	var button := Button.new()
	button.text = button_text
	var button_size := minimum_size
	if _is_higher_navigation:
		button_size.x = minf(button_size.x, get_viewport_rect().size.x - 40.0)
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", font_size)
	button.disabled = not is_available
	button.pressed.connect(on_pressed)
	entry.add_child(button)
	if not is_available:
		entry.add_child(_create_coming_soon_label())
	return entry


func _create_coming_soon_label() -> Label:
	var label := Label.new()
	label.text = COMING_SOON_TEXT
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", COMING_SOON_FONT_SIZE)
	label.add_theme_color_override("font_color", COMING_SOON_COLOR)
	return label


func _make_bar_style(color: Color, bar_height: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	var radius := int(bar_height / 2.0)
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_right = radius
	style.corner_radius_bottom_left = radius
	return style


func _make_progress_bar(bar_width: float, bar_height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(bar_width, bar_height)
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = 0.0
	bar.show_percentage = true
	bar.add_theme_stylebox_override(
		"background",
		_make_bar_style(PROGRESS_BACKGROUND_COLOR, bar_height),
	)
	bar.add_theme_stylebox_override("fill", _make_bar_style(PROGRESS_FILL_COLOR, bar_height))
	return bar


func _apply_progress_complete_style(bar: ProgressBar, is_complete: bool) -> void:
	var fill_color := PROGRESS_COMPLETE_COLOR if is_complete else PROGRESS_FILL_COLOR
	bar.add_theme_stylebox_override("fill", _make_bar_style(fill_color, bar.custom_minimum_size.y))


func _add_check_badge(button: Button) -> CheckBadge:
	var badge := CheckBadge.new()
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = BADGE_OFFSET_LEFT
	badge.offset_top = BADGE_OFFSET_TOP
	badge.offset_right = BADGE_OFFSET_RIGHT
	badge.offset_bottom = BADGE_OFFSET_BOTTOM
	badge.visible = false
	button.add_child(badge)
	return badge


func _refresh_subject_progress() -> void:
	var game_state := _game_manager.game_state
	if _is_higher_navigation:
		if _higher_topic_progress_bar == null:
			return
		var topic_index := _higher_category_index
		_higher_topic_progress_bar.max_value = maxi(
			1,
			game_state.subject_level_count(2, 0, topic_index),
		)
		_higher_topic_progress_bar.value = game_state.completed_level_count_for(2, 0, topic_index)
		_higher_topic_progress_bar.visible = true
		var is_topic_complete := game_state.is_subject_complete(2, 0, topic_index)
		_apply_progress_complete_style(_higher_topic_progress_bar, is_topic_complete)
		if _higher_topic_badge != null:
			_higher_topic_badge.visible = is_topic_complete
		return
	for subject_index in _subject_progress_bars:
		var bar: ProgressBar = _subject_progress_bars[subject_index]
		var study_index := game_state.current_study_level
		var year_index := game_state.current_school_year
		bar.max_value = maxi(
			1,
			game_state.subject_level_count(study_index, year_index, subject_index),
		)
		bar.value = game_state.completed_level_count_for(study_index, year_index, subject_index)
		bar.visible = true
		var is_complete := game_state.is_subject_complete(study_index, year_index, subject_index)
		_apply_progress_complete_style(bar, is_complete)
		(_subject_badges[subject_index] as CheckBadge).visible = is_complete


func _refresh_level_completion_feedback() -> void:
	if _level_buttons.is_empty():
		return
	var game_state := _game_manager.game_state
	var is_complete := game_state.is_subject_complete(
		game_state.current_study_level,
		game_state.current_school_year,
		game_state.current_subject
	)
	menu_levels.set_completed_banner_visible(is_complete)
	for level_index in _level_buttons.size():
		if _level_buttons[level_index] != null:
			_level_buttons[level_index].set_completed_visible(
				game_state.is_level_completed(level_index)
			)


func _ensure_completion_popup() -> void:
	if _completion_popup != null:
		return
	_completion_popup = ColorRect.new()
	_completion_popup.set_anchors_preset(Control.PRESET_FULL_RECT)
	_completion_popup.color = COMPLETION_DIM_COLOR
	_completion_popup.visible = false
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_completion_popup.add_child(center)
	_completion_panel = PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = COMPLETION_PANEL_COLOR
	panel_style.border_color = COMPLETION_PANEL_BORDER_COLOR
	panel_style.set_border_width_all(COMPLETION_PANEL_BORDER_WIDTH)
	panel_style.set_corner_radius_all(COMPLETION_PANEL_CORNER_RADIUS)
	panel_style.content_margin_left = COMPLETION_PANEL_MARGIN_X
	panel_style.content_margin_right = COMPLETION_PANEL_MARGIN_X
	panel_style.content_margin_top = COMPLETION_PANEL_MARGIN_Y
	panel_style.content_margin_bottom = COMPLETION_PANEL_MARGIN_Y
	_completion_panel.add_theme_stylebox_override("panel", panel_style)
	_completion_panel.custom_minimum_size = Vector2(COMPLETION_PANEL_MIN_WIDTH, 0)
	center.add_child(_completion_panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", COMPLETION_CONTENT_SEPARATION)
	_completion_panel.add_child(vbox)
	_completion_title_label = Label.new()
	_completion_title_label.text = COMPLETION_TITLE_TEXT
	_completion_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_completion_title_label.add_theme_font_size_override("font_size", COMPLETION_TITLE_FONT_SIZE)
	vbox.add_child(_completion_title_label)
	_completion_message_label = Label.new()
	_completion_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_completion_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_completion_message_label.custom_minimum_size = Vector2(COMPLETION_MESSAGE_MIN_WIDTH, 0)
	_completion_message_label.add_theme_font_size_override(
		"font_size",
		COMPLETION_MESSAGE_FONT_SIZE,
	)
	vbox.add_child(_completion_message_label)
	var continue_button := Button.new()
	continue_button.text = COMPLETION_CONTINUE_TEXT
	continue_button.custom_minimum_size = COMPLETION_BUTTON_MIN_SIZE
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_button.add_theme_font_size_override("font_size", COMPLETION_BUTTON_FONT_SIZE)
	continue_button.pressed.connect(_on_completion_continue_pressed)
	vbox.add_child(continue_button)
	add_child(_completion_popup)


func _on_completion_continue_pressed() -> void:
	_completion_popup.hide()


func show_subject_completion_popup(year_complete: bool) -> void:
	_ensure_completion_popup()
	if year_complete:
		_completion_message_label.text = COMPLETION_YEAR_MESSAGE
	else:
		_completion_message_label.text = COMPLETION_SUBJECT_MESSAGE
	_completion_popup.visible = true
	UIFeedback.appear(_completion_panel, 0.0)
	UIFeedback.pop(_completion_title_label, 0.0, TITLE_POP_SCALE, TITLE_POP_COLOR, Color.WHITE)
	UIFeedback.play_win(self)
	for fraction in CONFETTI_FRACTIONS:
		UIFeedback.spawn_confetti(
			self,
			Vector2(size.x * fraction, size.y * CONFETTI_HEIGHT_FRACTION),
		)


func _on_play_button_pressed() -> void:
	_show_study_levels_menu()


func _on_credits_button_pressed() -> void:
	menu_credits.show()


func _on_menu_credits_back() -> void:
	menu_credits.hide()


func _on_menu_study_levels_back() -> void:
	menu_study_levels.hide()


func _on_study_level_selected(study_level_index: int) -> void:
	_game_manager.game_state.select_study_level(study_level_index)
	menu_study_levels.hide()
	_is_higher_navigation = study_level_index == 2
	if _is_higher_navigation:
		_game_manager.game_state.select_school_year(0)
		_populate_higher_subjects()
		menu_subjects.show()
		return
	if _has_school_year_choice():
		_populate_school_years(study_level_index)
		menu_school_years.show()
		return
	_on_school_year_selected(0)


func _populate_higher_categories() -> void:
	for child in menu_school_years.buttons_container.get_children():
		child.queue_free()
	menu_school_years.title_label.text = _game_manager.game_data.study_levels[2].name
	menu_school_years.buttons_container.columns = 1
	var higher_subjects := _game_manager.game_data.school_year_of(2, 0).subjects
	for category_index in higher_subjects.size():
		var subject := higher_subjects[category_index]
		var entry := _create_choice_entry(
			subject.category_name,
			HIGHER_BUTTON_MIN_SIZE,
			subject.has_levels(),
			_on_higher_category_selected.bind(category_index),
			HIGHER_BUTTON_FONT_SIZE,
		)
		menu_school_years.buttons_container.add_child(entry)


func _on_higher_category_selected(category_index: int) -> void:
	_higher_category_index = category_index
	_game_manager.game_state.select_school_year(0)
	menu_school_years.hide()
	_populate_higher_topic()
	menu_subjects.show()


func _populate_higher_subjects() -> void:
	for child in menu_subjects.buttons_container.get_children():
		child.queue_free()
	var higher_subjects := _game_manager.game_data.school_year_of(2, 0).subjects
	menu_subjects.title_label.text = _game_manager.game_data.study_levels[2].name
	for subject_index in higher_subjects.size():
		var subject := higher_subjects[subject_index]
		var entry := _create_choice_entry(
			subject.name,
			HIGHER_BUTTON_MIN_SIZE,
			subject.has_levels(),
			_on_subject_selected.bind(subject_index),
			HIGHER_BUTTON_FONT_SIZE,
		)
		menu_subjects.buttons_container.add_child(entry)


func _populate_higher_topic() -> void:
	for child in menu_subjects.buttons_container.get_children():
		child.queue_free()
	var subject_index := _higher_category_index
	var subject := _game_manager.game_data.school_year_of(2, 0).subjects[subject_index]
	menu_subjects.title_label.text = subject.category_name
	var entry := _create_choice_entry(
		subject.name,
		HIGHER_BUTTON_MIN_SIZE,
		subject.has_levels(),
		_on_subject_selected.bind(subject_index),
		HIGHER_BUTTON_FONT_SIZE,
	)
	var bar_width := minf(
		HIGHER_BUTTON_MIN_SIZE.x, get_viewport_rect().size.x - HIGHER_PROGRESS_VIEWPORT_MARGIN
	)
	_higher_topic_progress_bar = _make_progress_bar(bar_width, SUBJECT_PROGRESS_HEIGHT)
	entry.add_child(_higher_topic_progress_bar)
	_higher_topic_badge = _add_check_badge(entry.get_child(0) as Button)

	menu_subjects.buttons_container.add_child(entry)
	_refresh_subject_progress()


func _has_school_year_choice() -> bool:
	var study_level := _game_manager.game_data.study_levels[
		_game_manager.game_state.current_study_level
	]
	return study_level.school_years.size() != 1


func _on_menu_school_years_back() -> void:
	menu_school_years.hide()
	_is_higher_navigation = false
	_show_study_levels_menu()


func _on_school_year_selected(school_year_index: int) -> void:
	_game_manager.game_state.select_school_year(school_year_index)
	menu_school_years.hide()
	_populate_subjects()
	menu_subjects.show()


func _on_menu_subjects_back() -> void:
	menu_subjects.hide()
	if _is_higher_navigation:
		_is_higher_navigation = false
		_show_study_levels_menu()
		return
	if _has_school_year_choice():
		menu_school_years.show()
		return
	_show_study_levels_menu()


func _on_subject_selected(subject_index: int) -> void:
	var game_state := _game_manager.game_state
	game_state.select_subject(subject_index)
	var study_level := _game_manager.game_data.study_levels[game_state.current_study_level]
	var school_year := study_level.school_years[game_state.current_school_year]
	if _is_higher_navigation:
		var subject := school_year.subjects[subject_index]
		menu_levels.title_label.text = (
			subject.display_title if not subject.display_title.is_empty() else subject.name
		)

	else:
		menu_levels.title_label.text = "%s - %s - %s" % [
			study_level.name,
			school_year.name,
			school_year.subjects[subject_index].name,
		]
	menu_subjects.hide()
	_build_level_grid()
	menu_levels.show()


func _on_cards_pressed() -> void:
	show_cards_menu()


func _on_cards_back_pressed() -> void:
	cards_menu.hide()
	menu_start.show()


func show_cards_menu() -> void:
	menu_start.hide()
	menu_study_levels.hide()
	menu_school_years.hide()
	menu_subjects.hide()
	menu_levels.hide()
	menu_credits.hide()
	cards_menu.refresh()
	cards_menu.show()
	show()


func show_subjects_menu() -> void:
	menu_start.hide()
	menu_study_levels.hide()
	menu_school_years.hide()
	menu_levels.hide()
	menu_credits.hide()
	cards_menu.hide()
	_refresh_subject_progress()
	menu_subjects.show()
	show()


func _on_menu_levels_back() -> void:
	menu_levels.hide()
	_refresh_subject_progress()
	menu_subjects.show()


func _build_level_grid() -> void:
	for child in menu_levels.grid_container.get_children():
		menu_levels.grid_container.remove_child(child)
		child.queue_free()
	var columns := menu_levels.grid_container.columns
	var game_state := _game_manager.game_state
	var levels := _game_manager.game_data.levels_of(
		game_state.current_study_level,
		game_state.current_school_year,
		game_state.current_subject,
	)
	_level_buttons.resize(levels.size())
	var rows: Array[Array] = []
	var index := 0
	var content_row := 0
	while index < levels.size():
		var row_size: int = min(columns, levels.size() - index)
		var row_level_indices := range(index, index + row_size)
		var is_reversed := content_row % 2 == 1
		if is_reversed:
			row_level_indices.reverse()
		var row: Array[int] = []
		if is_reversed:
			for _column in columns - row_size:
				row.append(-1)
		for level_index in row_level_indices:
			row.append(level_index)
		for _column in columns - row.size():
			row.append(-1)
		rows.append(row)
		index += row_size
		var connector_on_right := content_row % 2 == 0
		content_row += 1
		if index < levels.size():
			var connector_row: Array[int] = []
			if connector_on_right:
				for _column in columns - 1:
					connector_row.append(-1)
				connector_row.append(index)
			else:
				connector_row.append(index)
				for _column in columns - 1:
					connector_row.append(-1)
			rows.append(connector_row)
			index += 1
	rows.reverse()
	for r in rows.size():
		var render_row: Array = rows[r]
		for c in render_row.size():
			var level_index: int = render_row[c]
			if level_index == -1:
				menu_levels.grid_container.add_child(Control.new())
			else:
				_add_level_button(level_index)
	if menu_levels.grid_container.resized.is_connected(_on_levels_container_resized):
		menu_levels.grid_container.resized.disconnect(_on_levels_container_resized)
	menu_levels.grid_container.resized.connect(_on_levels_container_resized, CONNECT_ONE_SHOT)
	_on_levels_container_resized()
	if not _level_buttons.is_empty():
		_level_buttons[_game_manager.game_state.current_level].set_current(true)
	_refresh_level_completion_feedback()


func _add_level_button(level_index: int) -> void:
	var button_level := button_level_prefab.instantiate() as ButtonLevelUI
	button_level.initialize(level_index, _game_manager.game_state.is_level_unlocked(level_index))
	button_level.selected.connect(_on_level_selected)
	_level_buttons[level_index] = button_level
	menu_levels.grid_container.add_child(button_level)


func _on_level_unlocked(level_index: int) -> void:
	_level_buttons[level_index].set_unlocked(true)


func _on_all_levels_unlocked() -> void:
	if menu_levels.visible:
		_build_level_grid()


func _on_current_level_changed(level_index: int) -> void:
	for button_level in _level_buttons:
		button_level.set_current(false)
	_level_buttons[level_index].set_current(true)


func _on_level_selected(level_index: int) -> void:
	_game_manager.game_state.select_level(level_index)
	hide()
	_game_manager.level_manager.start_level(level_index)


func _on_levels_container_resized() -> void:
	menu_levels.scrol_container.scroll_vertical = 999_999_999
