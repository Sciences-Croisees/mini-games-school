@tool
class_name CrosswordGenerator
extends RefCounted

const MAX_ATTEMPTS := 100
const MAX_GRID_COLUMNS := 12
const MAX_GRID_ROWS := 12
const COLUMN_OVERFLOW_PENALTY := 1000
const ROW_OVERFLOW_PENALTY := 1000
const LONGEST_DIMENSION_WEIGHT := 100


static func regenerate(crossword_data: CrosswordData) -> void:
	var placements := generate(crossword_data.clues)
	if placements.is_empty():
		return
	var origin := placements[0].start
	for placement in placements:
		origin = Vector2i(mini(origin.x, placement.start.x), mini(origin.y, placement.start.y))
	for placement in placements:
		placement.word_data.grid_position = placement.start - origin
		placement.word_data.is_horizontal = placement.is_horizontal


static func generate(clues: Array[WordData]) -> Array[CrosswordWordPlacement]:
	var best_placements: Array[CrosswordWordPlacement] = []
	var best_unplaced: Array[WordData] = []
	if clues.is_empty():
		return best_placements
	var ordered_clues: Array[WordData] = clues.duplicate()
	ordered_clues.sort_custom(
		func(a: WordData, b: WordData) -> bool: return a.word.length() > b.word.length()
	)
	var best_score := 0
	for attempt in MAX_ATTEMPTS:
		var unplaced: Array[WordData] = []
		var is_first_word_horizontal := attempt % 2 == 0
		var placements := _place_connected_words(ordered_clues, unplaced, is_first_word_horizontal)
		var score := _layout_score(_placements_bounds(placements))
		var has_fewer_unplaced := unplaced.size() < best_unplaced.size()
		var is_more_compact := unplaced.size() == best_unplaced.size() and score < best_score
		if attempt == 0 or has_fewer_unplaced or is_more_compact:
			best_placements = placements
			best_unplaced = unplaced
			best_score = score
		ordered_clues.shuffle()
	for word_data in best_unplaced:
		best_placements.append(_find_fallback_placement(word_data, best_placements))
	return best_placements


static func _place_connected_words(
	ordered_clues: Array[WordData],
	unplaced: Array[WordData],
	is_first_word_horizontal: bool,
) -> Array[CrosswordWordPlacement]:
	var placements: Array[CrosswordWordPlacement] = [
		CrosswordWordPlacement.new(ordered_clues[0], Vector2i.ZERO, is_first_word_horizontal),
	]
	unplaced.append_array(ordered_clues.slice(1))
	var has_progress := true
	while has_progress and not unplaced.is_empty():
		has_progress = false
		for word_data in unplaced.duplicate():
			var placement := _find_crossing_placement(word_data, placements)
			if placement == null:
				continue
			placements.append(placement)
			unplaced.erase(word_data)
			has_progress = true
	return placements


static func _find_crossing_placement(
	word_data: WordData,
	placements: Array[CrosswordWordPlacement],
) -> CrosswordWordPlacement:
	var letters := _build_letter_grid(placements)
	var horizontal_cells := _build_direction_cells(placements, true)
	var vertical_cells := _build_direction_cells(placements, false)
	var bounds := _placements_bounds(placements)
	var best_candidate: CrosswordWordPlacement = null
	var best_score := 0
	for existing in placements:
		for existing_index in existing.word_data.word.length():
			var existing_letter := existing.word_data.word[existing_index]
			var cell := existing.cell_position(existing_index)
			for letter_index in word_data.word.length():
				if word_data.word[letter_index] != existing_letter:
					continue
				var is_horizontal := not existing.is_horizontal
				var start: Vector2i
				if is_horizontal:
					start = cell - Vector2i(letter_index, 0)
				else:
					start = cell - Vector2i(0, letter_index)
				var candidate := CrosswordWordPlacement.new(word_data, start, is_horizontal)
				var same_direction_cells := horizontal_cells if is_horizontal else vertical_cells
				if not _is_valid_placement(candidate, letters, same_direction_cells):
					continue
				var score := _layout_score(bounds.merge(_placement_rect(candidate)))
				if best_candidate == null or score < best_score:
					best_candidate = candidate
					best_score = score
	return best_candidate


static func _placement_rect(placement: CrosswordWordPlacement) -> Rect2i:
	var length := placement.word_data.word.length()
	var rect_size := Vector2i(length, 1) if placement.is_horizontal else Vector2i(1, length)
	return Rect2i(placement.start, rect_size)


static func _placements_bounds(placements: Array[CrosswordWordPlacement]) -> Rect2i:
	var bounds := _placement_rect(placements[0])
	for placement in placements:
		bounds = bounds.merge(_placement_rect(placement))
	return bounds


static func _layout_score(bounds: Rect2i) -> int:
	var column_overflow := maxi(0, bounds.size.x - MAX_GRID_COLUMNS)
	var row_overflow := maxi(0, bounds.size.y - MAX_GRID_ROWS)
	var longest_dimension := maxi(bounds.size.x, bounds.size.y)
	var overflow_score := column_overflow * COLUMN_OVERFLOW_PENALTY
	overflow_score += row_overflow * ROW_OVERFLOW_PENALTY
	return overflow_score + longest_dimension * LONGEST_DIMENSION_WEIGHT + bounds.get_area()


static func _is_valid_placement(
	candidate: CrosswordWordPlacement,
	letters: Dictionary,
	same_direction_cells: Dictionary,
) -> bool:
	var word := candidate.word_data.word
	if (letters.has(candidate.cell_position(-1))
			or letters.has(candidate.cell_position(word.length()))):
		return false
	var side_offset := Vector2i(0, 1) if candidate.is_horizontal else Vector2i(1, 0)
	for letter_index in word.length():
		var cell := candidate.cell_position(letter_index)
		if letters.has(cell):
			if letters[cell] != word[letter_index] or same_direction_cells.has(cell):
				return false
		elif letters.has(cell + side_offset) or letters.has(cell - side_offset):
			return false
	return true


static func _build_letter_grid(placements: Array[CrosswordWordPlacement]) -> Dictionary:
	var letters := {}
	for placement in placements:
		for letter_index in placement.word_data.word.length():
			letters[placement.cell_position(letter_index)] = placement.word_data.word[letter_index]
	return letters


static func _build_direction_cells(
	placements: Array[CrosswordWordPlacement],
	is_horizontal: bool,
) -> Dictionary:
	var cells := {}
	for placement in placements:
		if placement.is_horizontal != is_horizontal:
			continue
		for letter_index in placement.word_data.word.length():
			cells[placement.cell_position(letter_index)] = true
	return cells


static func _find_fallback_placement(
	word_data: WordData,
	placements: Array[CrosswordWordPlacement],
) -> CrosswordWordPlacement:
	var max_row := 0
	for existing in placements:
		for existing_index in existing.word_data.word.length():
			max_row = max(max_row, existing.cell_position(existing_index).y)
	return CrosswordWordPlacement.new(word_data, Vector2i(0, max_row + 2), true)
