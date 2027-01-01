class_name SaveManager
extends Manager



func initialize(game_manager: GameManager) -> void:
	super.initialize(game_manager)
	var saved := _read_saved()
	game_state.load_save_data(_subjects_of(saved))
	game_state.load_partial_progress(saved.get(SaveFormat.PARTIAL_KEY, {}))
	game_state.load_coins_data(saved.get(SaveFormat.COINS_KEY, {}))
	game_state.progress_changed.connect(_write_save)


func _read_saved() -> Dictionary:
	if not FileAccess.file_exists(SaveFormat.SAVE_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SaveFormat.SAVE_PATH))
	if not parsed is Dictionary or int(parsed.get(SaveFormat.VERSION_KEY, 0)) != SaveFormat.SAVE_VERSION:
		push_warning("Sauvegarde illisible ou d'une autre version, progression remise à zéro : %s"
			% SaveFormat.SAVE_PATH)
		return {}
	return parsed


func _subjects_of(saved: Dictionary) -> Dictionary:
	var subjects: Variant = saved.get(SaveFormat.SUBJECTS_KEY, {})
	return subjects if subjects is Dictionary else {}


func _write_save() -> void:
	var file := FileAccess.open(SaveFormat.SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning(
			"Impossible d'enregistrer la progression (%s) : %s" % [
				error_string(FileAccess.get_open_error()),
				SaveFormat.SAVE_PATH,
			]
		)
		return
	file.store_string(JSON.stringify({
		SaveFormat.VERSION_KEY: SaveFormat.SAVE_VERSION,
		SaveFormat.SUBJECTS_KEY: game_state.save_data(),
		SaveFormat.PARTIAL_KEY: game_state.partial_progress_data(),
		SaveFormat.COINS_KEY: game_state.save_coins_data(),
	}))
	file.close()
