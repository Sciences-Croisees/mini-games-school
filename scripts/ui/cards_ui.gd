class_name CardsUI
extends Control

signal back_pressed

const COIN_TEXTURE: Texture2D = preload("res://content/sprites/ui/coin_token.png")
const TILE_MIN_SIZE := Vector2(120, 154)
const ART_SIZE := Vector2(98, 82)
const CATALOG_PATH := "res://data/cards_collection.tres"
const TILE_FLIP_STAGGER := 0.05
const TILE_FLIP_DURATION := 0.34
const SHINE_OFFSET_STEP := 0.47
const ART_OFFSET_TOP := 6.0
const NAME_LABEL_OFFSET_X := 6.0
const NAME_LABEL_BOTTOM_OFFSET := -60.0
const NAME_LABEL_FONT_SIZE := 16
const LABEL_SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.35)
const LABEL_SHADOW_OFFSET := 2
const UNKNOWN_CARD_TEXT := "???"
const UNOWNED_NAME_COLOR := Color(0.72, 0.80, 0.92)
const TILE_CORNER_RADIUS := 14
const TILE_SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.30)
const TILE_SHADOW_SIZE := 8
const TILE_SHADOW_OFFSET_Y := 3.0
const TILE_UNOWNED_BG_COLOR := Color(0.24, 0.31, 0.48, 0.95)
const TILE_UNOWNED_BG_HOVER_COLOR := Color(0.29, 0.37, 0.56, 0.95)
const TILE_UNOWNED_BORDER_COLOR := Color(0.55, 0.66, 0.85, 0.90)
const TILE_UNOWNED_BORDER_WIDTH := 2
const TILE_COMMON_BG_COLOR := Color(0.14, 0.24, 0.44, 0.97)
const TILE_COMMON_BG_HOVER_COLOR := Color(0.19, 0.31, 0.54, 0.97)
const TILE_COMMON_BORDER_COLOR := Color(0.48, 0.70, 0.96, 0.95)
const TILE_COMMON_BORDER_WIDTH := 2
const TILE_RARE_BG_COLOR := Color(0.30, 0.22, 0.07, 0.97)
const TILE_RARE_BG_HOVER_COLOR := Color(0.38, 0.28, 0.09, 0.97)
const TILE_BORDER_WIDTH_RARE := 4
const TILE_INSOLITE_BG_COLOR := Color(0.28, 0.15, 0.46, 0.97)
const TILE_INSOLITE_BG_HOVER_COLOR := Color(0.36, 0.20, 0.58, 0.97)
const TILE_BORDER_WIDTH_INSOLITE := 3
const RARITY_COMMON_TEXT := "Carte commune"
const RARITY_RARE_TEXT := "Carte rare"
const RARITY_INSOLITE_TEXT := "Carte insolite"
const DETAIL_SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.5)
const DETAIL_ART_START_SCALE := 0.88
const DETAIL_ART_TILT := -0.045
const DETAIL_ART_POP_SCALE := 1.03
const DETAIL_ART_POP_DURATION := 0.20
const DETAIL_ART_SETTLE_DURATION := 0.14
const DETAIL_FLOAT_SCALE := 1.025
const DETAIL_FLOAT_DURATION := 1.5
const DETAIL_PANEL_CORNER_RADIUS := 24
const DETAIL_PANEL_MARGIN := 12.0
const DETAIL_PANEL_BG_COLOR := Color(0.04, 0.08, 0.20, 0.28)
const DETAIL_PANEL_SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.45)
const DETAIL_PANEL_SHADOW_SIZE := 14
const DETAIL_PANEL_SHADOW_OFFSET_Y := 6.0
const DETAIL_PANEL_COMMON_BORDER_COLOR := Color(0.55, 0.82, 1.0, 0.95)
const DETAIL_PANEL_BORDER_WIDTH_COMMON := 3
const DETAIL_PANEL_BORDER_WIDTH_RARE := 5
const DETAIL_PANEL_BORDER_WIDTH_INSOLITE := 4
const REVEAL_SHRINK_DURATION := 0.16
const REVEAL_GROW_DURATION := 0.34
const REVEAL_STRETCH_SCALE := 1.09
const REVEAL_STRETCH_DURATION := 0.17
const REVEAL_SETTLE_DURATION := 0.20
const CONFETTI_OFFSET_LEFT := Vector2(-80.0, 0.0)
const CONFETTI_OFFSET_RIGHT := Vector2(80.0, 0.0)
const COUNT_FORMAT := "%d / %d cartes"
const BUY_BUTTON_COMPLETE_TEXT := "Collection complète !"
const BUY_BUTTON_BUY_FORMAT := "Acheter une carte · %d"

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
	_catalog = load(CATALOG_PATH) as CardCollectionData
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
	tween.tween_interval(float(index) * TILE_FLIP_STAGGER)
	tween.tween_property(
		tile,
		"scale:x",
		1.0,
		TILE_FLIP_DURATION,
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
	art.shine_offset = float(index) * SHINE_OFFSET_STEP
	art.owned = owned
	art.rare = is_rare
	art.anchor_left = 0.5
	art.anchor_right = 0.5
	art.offset_left = -ART_SIZE.x / 2.0
	art.offset_right = ART_SIZE.x / 2.0
	art.offset_top = ART_OFFSET_TOP
	art.offset_bottom = ART_OFFSET_TOP + ART_SIZE.y
	art.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tile.add_child(art)
	var name_label := Label.new()
	name_label.anchor_right = 1.0
	name_label.anchor_top = 1.0
	name_label.anchor_bottom = 1.0
	name_label.offset_left = NAME_LABEL_OFFSET_X
	name_label.offset_right = -NAME_LABEL_OFFSET_X
	name_label.offset_top = NAME_LABEL_BOTTOM_OFFSET
	name_label.offset_bottom = -NAME_LABEL_OFFSET_X
	name_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", NAME_LABEL_FONT_SIZE)
	name_label.add_theme_constant_override("outline_size", 0)
	name_label.add_theme_color_override("font_shadow_color", LABEL_SHADOW_COLOR)
	name_label.add_theme_constant_override("shadow_offset_x", LABEL_SHADOW_OFFSET)
	name_label.add_theme_constant_override("shadow_offset_y", LABEL_SHADOW_OFFSET)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if owned:
		name_label.text = card.display_name
		name_label.add_theme_color_override("font_color", Color.WHITE)
	else:
		name_label.text = UNKNOWN_CARD_TEXT
		name_label.add_theme_color_override("font_color", UNOWNED_NAME_COLOR)
	tile.add_child(name_label)
	tile.pressed.connect(_on_tile_pressed.bind(card.card_id))
	return tile


func _tile_style(owned: bool, is_rare: bool, is_insolite: bool, hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(TILE_CORNER_RADIUS)
	if not owned:
		style.bg_color = TILE_UNOWNED_BG_HOVER_COLOR if hovered else TILE_UNOWNED_BG_COLOR
		style.border_color = TILE_UNOWNED_BORDER_COLOR
		style.set_border_width_all(TILE_UNOWNED_BORDER_WIDTH)
	elif is_insolite:
		style.bg_color = TILE_INSOLITE_BG_HOVER_COLOR if hovered else TILE_INSOLITE_BG_COLOR
		style.border_color = CardData.TILE_INSOLITE_BORDER_COLOR
		style.set_border_width_all(TILE_BORDER_WIDTH_INSOLITE)
	elif is_rare:
		style.bg_color = TILE_RARE_BG_HOVER_COLOR if hovered else TILE_RARE_BG_COLOR
		style.border_color = CardData.TILE_RARE_BORDER_COLOR
		style.set_border_width_all(TILE_BORDER_WIDTH_RARE)
	else:
		style.bg_color = TILE_COMMON_BG_HOVER_COLOR if hovered else TILE_COMMON_BG_COLOR
		style.border_color = TILE_COMMON_BORDER_COLOR
		style.set_border_width_all(TILE_COMMON_BORDER_WIDTH)
	if hovered:
		style.shadow_color = TILE_SHADOW_COLOR
		style.shadow_size = TILE_SHADOW_SIZE
		style.shadow_offset = Vector2(0.0, TILE_SHADOW_OFFSET_Y)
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
	var rarity_text := RARITY_COMMON_TEXT
	var rarity_color := CardData.RARITY_COMMON_COLOR
	if is_insolite:
		rarity_text = RARITY_INSOLITE_TEXT
		rarity_color = CardData.RARITY_INSOLITE_COLOR
	elif is_rare:
		rarity_text = RARITY_RARE_TEXT
		rarity_color = CardData.RARITY_RARE_COLOR
	detail_rarity_label.text = rarity_text
	detail_rarity_label.add_theme_color_override("font_color", rarity_color)
	detail_rarity_label.add_theme_color_override("font_shadow_color", DETAIL_SHADOW_COLOR)
	detail_rarity_label.add_theme_constant_override("shadow_offset_x", LABEL_SHADOW_OFFSET)
	detail_rarity_label.add_theme_constant_override("shadow_offset_y", LABEL_SHADOW_OFFSET)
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
	detail_art.scale = Vector2(DETAIL_ART_START_SCALE, DETAIL_ART_START_SCALE)
	detail_art.rotation = DETAIL_ART_TILT
	var tween := detail_art.create_tween()
	detail_art.set_meta(&"float_tween", tween)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2(DETAIL_ART_POP_SCALE, DETAIL_ART_POP_SCALE),
		DETAIL_ART_POP_DURATION,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(detail_art, "rotation", 0.0, DETAIL_ART_POP_DURATION)
	tween.tween_property(detail_art, "scale", Vector2.ONE, DETAIL_ART_SETTLE_DURATION)
	tween.tween_callback(_start_detail_float)


func _start_detail_float() -> void:
	_kill_detail_tween()
	var tween := detail_art.create_tween().set_loops()
	detail_art.set_meta(&"float_tween", tween)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2(DETAIL_FLOAT_SCALE, DETAIL_FLOAT_SCALE),
		DETAIL_FLOAT_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2.ONE,
		DETAIL_FLOAT_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _detail_panel_style(is_rare: bool, is_insolite: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(DETAIL_PANEL_CORNER_RADIUS)
	style.content_margin_left = DETAIL_PANEL_MARGIN
	style.content_margin_top = DETAIL_PANEL_MARGIN
	style.content_margin_right = DETAIL_PANEL_MARGIN
	style.content_margin_bottom = DETAIL_PANEL_MARGIN
	style.bg_color = DETAIL_PANEL_BG_COLOR
	style.shadow_color = DETAIL_PANEL_SHADOW_COLOR
	style.shadow_size = DETAIL_PANEL_SHADOW_SIZE
	style.shadow_offset = Vector2(0.0, DETAIL_PANEL_SHADOW_OFFSET_Y)
	if is_insolite:
		style.border_color = CardData.TILE_INSOLITE_BORDER_COLOR
		style.set_border_width_all(DETAIL_PANEL_BORDER_WIDTH_INSOLITE)
	elif is_rare:
		style.border_color = CardData.TILE_RARE_BORDER_COLOR
		style.set_border_width_all(DETAIL_PANEL_BORDER_WIDTH_RARE)
	else:
		style.border_color = DETAIL_PANEL_COMMON_BORDER_COLOR
		style.set_border_width_all(DETAIL_PANEL_BORDER_WIDTH_COMMON)
	return style


func _on_buy_pressed() -> void:
	var pool := _unowned_cards()
	if pool.is_empty():
		return
	if not _game_state.try_spend_coins(GameState.CARD_COST):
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
		REVEAL_SHRINK_DURATION,
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void: UIFeedback.spawn_confetti(self, center))
	tween.tween_property(
		tile,
		"scale:x",
		1.0,
		REVEAL_GROW_DURATION,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(
		tile,
		"scale:y",
		REVEAL_STRETCH_SCALE,
		REVEAL_STRETCH_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(tile, "scale:y", 1.0, REVEAL_SETTLE_DURATION)
	if picked.rarity == CardData.RARITY_RARE:
		tween.tween_callback(
			func() -> void: UIFeedback.spawn_confetti(self, center + CONFETTI_OFFSET_LEFT)
		)
		tween.tween_callback(
			func() -> void: UIFeedback.spawn_confetti(self, center + CONFETTI_OFFSET_RIGHT)
		)


func _unowned_cards() -> Array[CardData]:
	var pool: Array[CardData] = []
	for card in _catalog.cards:
		if not _game_state.has_card(card.card_id):
			pool.append(card)
	return pool


func _refresh_buy_state() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	count_label.text = COUNT_FORMAT % [_game_state.owned_card_count(), _catalog.cards.size()]
	var complete := _unowned_cards().is_empty()
	buy_button.disabled = complete or not _game_state.has_coins(GameState.CARD_COST)
	buy_button.text = (
		BUY_BUTTON_COMPLETE_TEXT if complete else BUY_BUTTON_BUY_FORMAT % GameState.CARD_COST
	)
	buy_button.icon = null if complete else COIN_TEXTURE


func _on_coins_changed() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	_refresh_buy_state()


func _on_collection_back_pressed() -> void:
	back_pressed.emit()


func _on_detail_back_pressed() -> void:
	_show_collection_page()
