class_name CardsUI
extends Control

signal back_pressed

const COIN_TEXTURE: Texture2D = preload("res://content/sprites/ui/coin_token.png")
const TILE_MIN_SIZE := Vector2(120, 154)
const ART_SIZE := Vector2(98, 82)

@export var collection_page: Control
@export var detail_page: Control
@export var grid_container: GridContainer
@export var count_label: Label
@export var buy_button: Button
@export var coin_counter: CoinCounter
@export var detail_art_panel: PanelContainer
@export var detail_art: CardArt
@export var detail_name_label: Label
@export var detail_rarity_label: Label
@export var detail_description_label: Label
@export var shared_background: TextureRect
@export var detail_background: TextureRect

var _game_state: GameState
var _catalog: CardCollectionData
var _cards_by_id: Dictionary = {}
var _tiles: Dictionary = {}


func initialize(game_manager: GameManager) -> void:
	_game_state = game_manager.game_state
	_catalog = load("res://data/cards_collection.tres") as CardCollectionData
	_cards_by_id.clear()
	for card in _catalog.cards:
		_cards_by_id[card.card_id] = card
	coin_counter.set_coins(_game_state.gold_coins)
	_game_state.coins_changed.connect(_on_coins_changed)
	buy_button.pressed.connect(_on_buy_pressed)
	refresh()


func refresh() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	_rebuild_tiles(true)
	_refresh_buy_state()
	_show_collection_page()


func _card_texture(card: CardData) -> Texture2D:
	if card.art_texture_path == "" or not ResourceLoader.exists(card.art_texture_path):
		return null
	return load(card.art_texture_path) as Texture2D


func _kill_detail_tween() -> void:
	if detail_art.has_meta(&"float_tween"):
		var tween: Tween = detail_art.get_meta(&"float_tween")
		if tween != null and tween.is_valid():
			tween.kill()


func _show_collection_page() -> void:
	_kill_detail_tween()
	shared_background.show()
	detail_background.hide()
	collection_page.show()
	detail_page.hide()


func _rebuild_tiles(animate_in: bool) -> void:
	for child in grid_container.get_children():
		grid_container.remove_child(child)
		child.queue_free()
	_tiles.clear()
	var index := 0
	for card in _catalog.cards:
		var tile := _make_tile(card, index)
		_tiles[card.card_id] = tile
		grid_container.add_child(tile)
		if animate_in:
			call_deferred("_begin_tile_flip", tile, index)
		index += 1


func _begin_tile_flip(tile: Button, index: int) -> void:
	if not is_instance_valid(tile) or tile.get_parent() == null:
		return
	tile.pivot_offset = tile.size / 2.0
	tile.scale = Vector2(0.0, 1.0)
	var tween := tile.create_tween()
	tween.tween_interval(float(index) * 0.05)
	tween.tween_property(
		tile,
		"scale:x",
		1.0,
		0.34,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_tile(card: CardData, index: int) -> Button:
	var owned := _game_state.has_card(card.card_id)
	var is_rare := card.rarity == CardData.RARITY_RARE
	var is_insolite := card.rarity == CardData.RARITY_INSOLITE
	var tile := Button.new()
	tile.custom_minimum_size = TILE_MIN_SIZE
	tile.focus_mode = Control.FOCUS_NONE
	tile.add_theme_stylebox_override("normal", _tile_style(owned, is_rare, is_insolite, false))
	tile.add_theme_stylebox_override("hover", _tile_style(owned, is_rare, is_insolite, true))
	tile.add_theme_stylebox_override("pressed", _tile_style(owned, is_rare, is_insolite, false))
	tile.add_theme_stylebox_override("focus", _tile_style(owned, is_rare, is_insolite, false))
	var art := CardArt.new()
	art.art_kind = card.art_kind
	art.texture = _card_texture(card)
	art.shine_offset = float(index) * 0.47
	art.owned = owned
	art.rare = is_rare
	art.anchor_left = 0.5
	art.anchor_right = 0.5
	art.offset_left = -ART_SIZE.x / 2.0
	art.offset_right = ART_SIZE.x / 2.0
	art.offset_top = 6.0
	art.offset_bottom = 6.0 + ART_SIZE.y
	art.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tile.add_child(art)
	var name_label := Label.new()
	name_label.anchor_right = 1.0
	name_label.anchor_top = 1.0
	name_label.anchor_bottom = 1.0
	name_label.offset_left = 6.0
	name_label.offset_right = -6.0
	name_label.offset_top = -60.0
	name_label.offset_bottom = -6.0
	name_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_constant_override("outline_size", 0)
	name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.35))
	name_label.add_theme_constant_override("shadow_offset_x", 2)
	name_label.add_theme_constant_override("shadow_offset_y", 2)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if owned:
		name_label.text = card.display_name
		name_label.add_theme_color_override("font_color", Color.WHITE)
	else:
		name_label.text = "???"
		name_label.add_theme_color_override("font_color", Color(0.72, 0.80, 0.92))
	tile.add_child(name_label)
	tile.pressed.connect(_on_tile_pressed.bind(card.card_id))
	return tile


func _tile_style(owned: bool, is_rare: bool, is_insolite: bool, hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(14)
	if not owned:
		style.bg_color = Color(0.29, 0.37, 0.56, 0.95) if hovered else Color(0.24, 0.31, 0.48, 0.95)
		style.border_color = Color(0.55, 0.66, 0.85, 0.90)
		style.set_border_width_all(2)
	elif is_insolite:
		style.bg_color = Color(0.36, 0.20, 0.58, 0.97) if hovered else Color(0.28, 0.15, 0.46, 0.97)
		style.border_color = Color(0.78, 0.52, 1.0)
		style.set_border_width_all(3)
	elif is_rare:
		style.bg_color = Color(0.38, 0.28, 0.09, 0.97) if hovered else Color(0.30, 0.22, 0.07, 0.97)
		style.border_color = Color(1.0, 0.78, 0.22)
		style.set_border_width_all(4)
	else:
		style.bg_color = Color(0.19, 0.31, 0.54, 0.97) if hovered else Color(0.14, 0.24, 0.44, 0.97)
		style.border_color = Color(0.48, 0.70, 0.96, 0.95)
		style.set_border_width_all(2)
	if hovered:
		style.shadow_color = Color(0.0, 0.0, 0.0, 0.30)
		style.shadow_size = 8
		style.shadow_offset = Vector2(0.0, 3.0)
	return style


func _on_tile_pressed(card_id: String) -> void:
	if not _game_state.has_card(card_id):
		if _tiles.has(card_id):
			UIFeedback.shake(_tiles[card_id])
		return
	_show_detail(_cards_by_id[card_id])


func _show_detail(card: CardData) -> void:
	var is_rare := card.rarity == CardData.RARITY_RARE
	var is_insolite := card.rarity == CardData.RARITY_INSOLITE
	detail_art.art_kind = card.art_kind
	detail_art.texture = _card_texture(card)
	detail_art.shine_offset = 0.0
	detail_art.owned = true
	detail_art.rare = is_rare
	detail_name_label.text = card.display_name
	var rarity_text := "Carte commune"
	var rarity_color := Color(0.62, 0.76, 0.92)
	if is_insolite:
		rarity_text = "Carte insolite"
		rarity_color = Color(0.82, 0.62, 1.0)
	elif is_rare:
		rarity_text = "Carte rare"
		rarity_color = Color(1.0, 0.78, 0.25)
	detail_rarity_label.text = rarity_text
	detail_rarity_label.add_theme_color_override("font_color", rarity_color)
	detail_rarity_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.5))
	detail_rarity_label.add_theme_constant_override("shadow_offset_x", 2)
	detail_rarity_label.add_theme_constant_override("shadow_offset_y", 2)
	detail_description_label.text = card.description
	detail_art_panel.add_theme_stylebox_override("panel", _detail_panel_style(is_rare, is_insolite))
	shared_background.hide()
	detail_background.show()
	collection_page.hide()
	detail_page.show()
	_animate_detail_art()


func _animate_detail_art() -> void:
	_kill_detail_tween()
	var art_size := detail_art.size
	if art_size == Vector2.ZERO:
		art_size = detail_art.get_combined_minimum_size()
	detail_art.pivot_offset = art_size / 2.0
	detail_art.scale = Vector2(0.88, 0.88)
	detail_art.rotation = -0.045
	var tween := detail_art.create_tween()
	detail_art.set_meta(&"float_tween", tween)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2(1.03, 1.03),
		0.20,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(detail_art, "rotation", 0.0, 0.20)
	tween.tween_property(detail_art, "scale", Vector2.ONE, 0.14)
	tween.tween_callback(_start_detail_float)


func _start_detail_float() -> void:
	_kill_detail_tween()
	var tween := detail_art.create_tween().set_loops()
	detail_art.set_meta(&"float_tween", tween)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2(1.025, 1.025),
		1.5,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2.ONE,
		1.5,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _detail_panel_style(is_rare: bool, is_insolite: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(24)
	style.content_margin_left = 12.0
	style.content_margin_top = 12.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 12.0
	style.bg_color = Color(0.04, 0.08, 0.20, 0.28)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0.0, 6.0)
	if is_insolite:
		style.border_color = Color(0.78, 0.52, 1.0)
		style.set_border_width_all(4)
	elif is_rare:
		style.border_color = Color(1.0, 0.78, 0.22)
		style.set_border_width_all(5)
	else:
		style.border_color = Color(0.55, 0.82, 1.0, 0.95)
		style.set_border_width_all(3)
	return style


func _on_buy_pressed() -> void:
	var pool := _unowned_cards()
	if pool.is_empty():
		return
	if not _game_state.try_spend_coins(3):
		coin_counter.shake()
		return
	var picked: CardData = pool[randi() % pool.size()]
	_game_state.grant_card(picked.card_id)
	_rebuild_tiles(false)
	_refresh_buy_state()
	UIFeedback.play_win(self)
	call_deferred("_animate_picked_reveal", picked)


func _animate_picked_reveal(picked: CardData) -> void:
	if not _tiles.has(picked.card_id):
		return
	var tile: Button = _tiles[picked.card_id]
	if not is_instance_valid(tile):
		return
	tile.pivot_offset = tile.size / 2.0
	var center := tile.get_global_rect().get_center() - get_global_rect().position
	var tween := tile.create_tween()
	tween.tween_property(
		tile,
		"scale:x",
		0.0,
		0.16,
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void: UIFeedback.spawn_confetti(self, center))
	tween.tween_property(
		tile,
		"scale:x",
		1.0,
		0.34,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(
		tile,
		"scale:y",
		1.09,
		0.17,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(tile, "scale:y", 1.0, 0.20)
	if picked.rarity == CardData.RARITY_RARE:
		tween.tween_callback(
			func() -> void: UIFeedback.spawn_confetti(self, center + Vector2(-80.0, 0.0))
		)
		tween.tween_callback(
			func() -> void: UIFeedback.spawn_confetti(self, center + Vector2(80.0, 0.0))
		)


func _unowned_cards() -> Array[CardData]:
	var pool: Array[CardData] = []
	for card in _catalog.cards:
		if not _game_state.has_card(card.card_id):
			pool.append(card)
	return pool


func _refresh_buy_state() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	var insolite_total := 0
	var insolite_owned := 0
	for card in _catalog.cards:
		if card.rarity == CardData.RARITY_INSOLITE:
			insolite_total += 1
			if _game_state.has_card(card.card_id):
				insolite_owned += 1
	count_label.text = "%d / %d cartes · %d / %d insolites" % [
		_game_state.owned_card_count(),
		_catalog.cards.size(),
		insolite_owned,
		insolite_total,
	]
	var complete := _unowned_cards().is_empty()
	buy_button.disabled = complete or not _game_state.has_coins(3)
	buy_button.text = "Collection complète !" if complete else "Acheter une carte · 3"
	buy_button.icon = null if complete else COIN_TEXTURE


func _on_coins_changed() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	_refresh_buy_state()


func _on_collection_back_pressed() -> void:
	back_pressed.emit()


func _on_detail_back_pressed() -> void:
	_show_collection_page()
