class_name CardsUI
extends Control

signal back_pressed


@export var presentation: CardsPresentation
@export var cards_theme: Theme
@export var catalog: CardCollectionData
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
var _game_data: GameData
var _catalog: CardCollectionData
var _cards_by_id: Dictionary = {}
var _tiles: Dictionary = {}


func initialize(game_manager: GameManager) -> void:
	_game_state = game_manager.game_state
	_game_data = game_manager.game_data
	detail_art.presentation = presentation
	_catalog = catalog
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
	tween.tween_interval(float(index) * presentation.tile_flip_stagger)
	tween.tween_property(
		tile,
		"scale:x",
		1.0,
		presentation.tile_flip_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_tile(card: CardData, index: int) -> Button:
	var tile := CardTile.new()
	tile.initialize(card, _game_state.has_card(card.card_id), index, presentation, cards_theme)
	tile.pressed.connect(_on_tile_pressed.bind(card.card_id))
	return tile

func _on_tile_pressed(card_id: String) -> void:
	if not _game_state.has_card(card_id):
		if _tiles.has(card_id):
			UIFeedback.shake(_tiles[card_id])
		return
	_show_detail(_cards_by_id[card_id])


func _show_detail(card: CardData) -> void:
	var is_rare := card.rarity == CardData.Rarity.RARE
	var is_insolite := card.rarity == CardData.Rarity.INSOLITE
	detail_art.texture = card.artwork
	detail_art.shine_offset = 0.0
	detail_art.owned = true
	detail_art.rare = is_rare
	detail_name_label.text = card.display_name
	var rarity_text := presentation.rarity_common_text
	var rarity_color := cards_theme.get_color("rarity_common", "CardsUI")
	if is_insolite:
		rarity_text = presentation.rarity_insolite_text
		rarity_color = cards_theme.get_color("rarity_insolite", "CardsUI")
	elif is_rare:
		rarity_text = presentation.rarity_rare_text
		rarity_color = cards_theme.get_color("rarity_rare", "CardsUI")
	detail_rarity_label.text = rarity_text
	detail_rarity_label.add_theme_color_override("font_color", rarity_color)
	detail_rarity_label.add_theme_color_override(
		"font_shadow_color", cards_theme.get_color("detail_shadow", "CardsUI")
	)
	detail_rarity_label.add_theme_constant_override(
		"shadow_offset_x", cards_theme.get_constant("name_shadow_offset", "CardsUI")
	)
	detail_rarity_label.add_theme_constant_override(
		"shadow_offset_y", cards_theme.get_constant("name_shadow_offset", "CardsUI")
	)
	detail_description_label.text = card.description
	var detail_style_name := "detail_common"
	if is_insolite:
		detail_style_name = "detail_insolite"
	elif is_rare:
		detail_style_name = "detail_rare"
	detail_art_panel.add_theme_stylebox_override(
		"panel", cards_theme.get_stylebox(detail_style_name, "CardsUI")
	)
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
	detail_art.scale = Vector2(presentation.detail_art_start_scale, presentation.detail_art_start_scale)
	detail_art.rotation = presentation.detail_art_tilt
	var tween := detail_art.create_tween()
	detail_art.set_meta(&"float_tween", tween)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2(presentation.detail_art_pop_scale, presentation.detail_art_pop_scale),
		presentation.detail_art_pop_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(detail_art, "rotation", 0.0, presentation.detail_art_pop_duration)
	tween.tween_property(detail_art, "scale", Vector2.ONE, presentation.detail_art_settle_duration)
	tween.tween_callback(_start_detail_float)


func _start_detail_float() -> void:
	_kill_detail_tween()
	var tween := detail_art.create_tween().set_loops()
	detail_art.set_meta(&"float_tween", tween)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2(presentation.detail_float_scale, presentation.detail_float_scale),
		presentation.detail_float_duration,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(
		detail_art,
		"scale",
		Vector2.ONE,
		presentation.detail_float_duration,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_buy_pressed() -> void:
	var pool := _unowned_cards()
	if pool.is_empty():
		return
	if not _game_state.try_spend_coins(_game_data.card_cost):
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
		presentation.reveal_shrink_duration,
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void: UIFeedback.spawn_confetti(self, center))
	tween.tween_property(
		tile,
		"scale:x",
		1.0,
		presentation.reveal_grow_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(
		tile,
		"scale:y",
		presentation.reveal_stretch_scale,
		presentation.reveal_stretch_duration,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(tile, "scale:y", 1.0, presentation.reveal_settle_duration)
	if picked.rarity == CardData.Rarity.RARE:
		tween.tween_callback(
			func() -> void: UIFeedback.spawn_confetti(self, center + presentation.confetti_offset_left)
		)
		tween.tween_callback(
			func() -> void: UIFeedback.spawn_confetti(self, center + presentation.confetti_offset_right)
		)


func _unowned_cards() -> Array[CardData]:
	var pool: Array[CardData] = []
	for card in _catalog.cards:
		if not _game_state.has_card(card.card_id):
			pool.append(card)
	return pool


func _refresh_buy_state() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	count_label.text = presentation.count_format % [_game_state.owned_card_count(), _catalog.cards.size()]
	var complete := _unowned_cards().is_empty()
	buy_button.disabled = complete or not _game_state.has_coins(_game_data.card_cost)
	buy_button.text = (
		presentation.buy_button_complete_text if complete else presentation.buy_button_buy_format % _game_data.card_cost
	)
	buy_button.icon = null if complete else cards_theme.get_icon("coin_token", "CardsUI")


func _on_coins_changed() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	_refresh_buy_state()


func _on_collection_back_pressed() -> void:
	back_pressed.emit()


func _on_detail_back_pressed() -> void:
	_show_collection_page()
