class_name GameState
extends RefCounted

signal level_unlocked(level_index: int)
signal current_level_changed(level_index: int)
signal all_levels_unlocked
signal progress_changed
signal coins_changed


var current_study_level: int
var current_school_year: int
var current_subject: int
var _current_levels: Dictionary = {}
var are_all_levels_unlocked := false
var _completed_levels: Dictionary = {}
var _level_counts: Dictionary = {}
var _subject_save_keys: Dictionary = {}
var _partial_progress: Dictionary = {}
var gold_coins: int = 0
var _game_data: GameData
var _rewarded_mini_games: Dictionary = {}
var _owned_cards: Dictionary = {}

var current_level: int:
	get:
		return _current_levels.get(_progress_key(), 0)


func _init(game_data: GameData) -> void:
	_game_data = game_data
	current_study_level = 0
	current_school_year = 0
	current_subject = 0
	for study_level_index in game_data.study_levels.size():
		var study_level := game_data.study_levels[study_level_index]
		var school_years := study_level.school_years
		for school_year_index in school_years.size():
			var school_year := school_years[school_year_index]
			var subjects := school_year.subjects
			for subject_index in subjects.size():
				var key := Vector3i(study_level_index, school_year_index, subject_index)
				_current_levels[key] = 0
				_completed_levels[key] = {}
				_level_counts[key] = subjects[subject_index].levels.size()
				var save_key := "%s/%s/%s" % [
					study_level.name,
					school_year.name,
					subjects[subject_index].name,
				]
				if study_level_index == 2:
					save_key += "/%s" % SaveFormat.HIGHER_PROGRESS_REVISION
				_subject_save_keys[key] = save_key


func save_data() -> Dictionary:
	var subjects := {}
	for key: Vector3i in _subject_save_keys:
		var completed_levels: Array = _completed_levels[key].keys()
		if completed_levels.is_empty() and _current_levels[key] == 0:
			continue
		subjects[_subject_save_keys[key]] = {
			SaveFormat.SAVE_COMPLETED_KEY: completed_levels,
			SaveFormat.SAVE_CURRENT_KEY: _current_levels[key],
		}
	return subjects


func load_save_data(subjects: Dictionary) -> void:
	for key: Vector3i in _subject_save_keys:
		var saved_subject: Variant = subjects.get(_subject_save_keys[key])
		if not saved_subject is Dictionary:
			continue
		var level_count_of_subject: int = _level_counts[key]
		var saved_completed: Variant = saved_subject.get(SaveFormat.SAVE_COMPLETED_KEY, [])
		if saved_completed is Array:
			for saved_level_index: Variant in saved_completed:
				var level_index := int(saved_level_index)
				if level_index >= 0 and level_index < level_count_of_subject:
					_completed_levels[key][level_index] = true
		_current_levels[key] = clampi(
			int(saved_subject.get(SaveFormat.SAVE_CURRENT_KEY, 0)), 0, maxi(0, level_count_of_subject - 1)
		)


func select_study_level(study_level_index: int) -> void:
	current_study_level = study_level_index


func select_school_year(school_year_index: int) -> void:
	current_school_year = school_year_index


func select_subject(subject_index: int) -> void:
	current_subject = subject_index


func is_level_unlocked(level_index: int) -> bool:
	if are_all_levels_unlocked or level_index == 0:
		return true
	return _completed_levels[_progress_key()].has(level_index - 1)


func unlock_all_levels() -> void:
	are_all_levels_unlocked = true
	all_levels_unlocked.emit()


func completed_level_count(study_level_index: int) -> int:
	var total := 0
	for key: Vector3i in _completed_levels:
		if key.x == study_level_index:
			total += _completed_levels[key].size()
	return total


func completed_level_count_for(
	study_level_index: int,
	school_year_index: int,
	subject_index: int,
) -> int:
	return _completed_levels[Vector3i(study_level_index, school_year_index, subject_index)].size()


func subject_level_count(study_level_index: int, school_year_index: int, subject_index: int) -> int:
	return _level_counts[Vector3i(study_level_index, school_year_index, subject_index)]


func is_level_completed(level_index: int) -> bool:
	return _completed_levels[_progress_key()].has(level_index)


func is_subject_complete(
	study_level_index: int,
	school_year_index: int,
	subject_index: int,
) -> bool:
	var key := Vector3i(study_level_index, school_year_index, subject_index)
	var total: int = _level_counts[key]
	return total > 0 and _completed_levels[key].size() >= total


func is_school_year_complete(study_level_index: int, school_year_index: int) -> bool:
	var found := false
	for key: Vector3i in _level_counts:
		if key.x != study_level_index or key.y != school_year_index:
			continue
		if _level_counts[key] <= 0:
			continue
		found = true
		if _completed_levels[key].size() < _level_counts[key]:
			return false
	return found


func is_study_level_complete(study_level_index: int) -> bool:
	var found := false
	for key: Vector3i in _level_counts:
		if key.x != study_level_index:
			continue
		if _level_counts[key] <= 0:
			continue
		found = true
		if _completed_levels[key].size() < _level_counts[key]:
			return false
	return found


func level_count(study_level_index: int) -> int:
	var total := 0
	for key: Vector3i in _level_counts:
		if key.x == study_level_index:
			total += _level_counts[key]
	return total


func select_level(level_index: int) -> void:
	_current_levels[_progress_key()] = level_index
	current_level_changed.emit(level_index)
	progress_changed.emit()


func complete_level(level_index: int) -> void:
	var key := _progress_key()
	var completed_levels: Dictionary = _completed_levels[key]
	_partial_progress.erase(_partial_key(level_index))
	if completed_levels.has(level_index):
		return
	completed_levels[level_index] = true
	var next_level_index := level_index + 1
	if next_level_index >= _level_counts[key]:
		progress_changed.emit()
		return
	level_unlocked.emit(next_level_index)
	select_level(next_level_index)


func has_coins(amount: int) -> bool:
	return gold_coins >= amount


func add_coins(amount: int) -> void:
	gold_coins += amount
	coins_changed.emit()
	progress_changed.emit()


func try_spend_coins(amount: int) -> bool:
	if not has_coins(amount):
		return false
	gold_coins -= amount
	coins_changed.emit()
	progress_changed.emit()
	return true


func reward_mini_game_completed(level_index: int, mini_game_index: int) -> bool:
	var key := _reward_key(level_index, mini_game_index)
	if _rewarded_mini_games.has(key):
		return false
	_rewarded_mini_games[key] = true
	add_coins(_game_data.reward_coins_per_mini_game)
	return true


func save_coins_data() -> Dictionary:
	return {
		SaveFormat.SAVE_COINS_AMOUNT_KEY: gold_coins,
		SaveFormat.SAVE_REWARDED_KEY: _rewarded_mini_games.keys(),
		SaveFormat.SAVE_CARDS_KEY: _owned_cards.keys(),
	}


func load_coins_data(data: Variant) -> void:
	if not data is Dictionary:
		return
	gold_coins = maxi(0, int(data.get(SaveFormat.SAVE_COINS_AMOUNT_KEY, 0)))
	for key in data.get(SaveFormat.SAVE_REWARDED_KEY, []):
		_rewarded_mini_games[str(key)] = true
	for card_id in data.get(SaveFormat.SAVE_CARDS_KEY, []):
		_owned_cards[str(card_id)] = true
	coins_changed.emit()


func has_card(card_id: String) -> bool:
	return _owned_cards.has(card_id)


func owned_card_count() -> int:
	return _owned_cards.size()


func grant_card(card_id: String) -> bool:
	if _owned_cards.has(card_id):
		return false
	_owned_cards[card_id] = true
	progress_changed.emit()
	return true


func _reward_key(level_index: int, mini_game_index: int) -> String:
	var key := _progress_key()
	return "%d/%d/%d/%d/%d" % [key.x, key.y, key.z, level_index, mini_game_index]


func _progress_key() -> Vector3i:
	return Vector3i(current_study_level, current_school_year, current_subject)


func _partial_key(level_index: int) -> String:
	var key := _progress_key()
	return "%d/%d/%d/%d" % [key.x, key.y, key.z, level_index]


func save_partial_progress(level_index: int, kind: String, state: Dictionary) -> void:
	_partial_progress[_partial_key(level_index)] = { SaveFormat.SAVE_KIND_KEY: kind, SaveFormat.SAVE_STATE_KEY: state }
	progress_changed.emit()


func partial_progress(level_index: int) -> Dictionary:
	return _partial_progress.get(_partial_key(level_index), {})


func clear_partial_progress(level_index: int) -> void:
	if not _partial_progress.has(_partial_key(level_index)):
		return
	_partial_progress.erase(_partial_key(level_index))
	progress_changed.emit()


func partial_progress_data() -> Dictionary:
	return _partial_progress.duplicate(true)


func load_partial_progress(data: Variant) -> void:
	if not data is Dictionary:
		return
	for key: Variant in data:
		var entry: Variant = data[key]
		if not entry is Dictionary:
			continue
		_partial_progress[key] = entry
