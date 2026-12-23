class_name CardsUI
extends Control

signal back_pressed

const TILE_MIN_SIZE := Vector2(150, 168)
const ART_SIZE := Vector2(90, 90)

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

var _game_manager: GameManager
var _game_state: GameState
var _catalog: CardCollectionData
var _cards_by_id: Dictionary = {}
var _tiles: Dictionary = {}


func initialize(game_manager: GameManager) -> void:
	_game_manager = game_manager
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
	_rebuild_tiles()
	_refresh_buy_state()
	_show_collection_page()


func _show_collection_page() -> void:
	collection_page.show()
	detail_page.hide()


func _rebuild_tiles() -> void:
	for child in grid_container.get_children():
		grid_container.remove_child(child)
		child.queue_free()
	_tiles.clear()
	for card in _catalog.cards:
		var tile := _make_tile(card)
		_tiles[card.card_id] = tile
		grid_container.add_child(tile)


func _make_tile(card: CardData) -> Button:
	var owned := _game_state.has_card(card.card_id)
	var is_rare := card.rarity == CardData.RARITY_RARE
	var tile := Button.new()
	tile.custom_minimum_size = TILE_MIN_SIZE
	tile.focus_mode = Control.FOCUS_NONE
	var style := _tile_style(owned, is_rare)
	tile.add_theme_stylebox_override("normal", style)
	tile.add_theme_stylebox_override("hover", style)
	tile.add_theme_stylebox_override("pressed", style)
	tile.add_theme_stylebox_override("focus", style)
	var art := CardArt.new()
	art.art_kind = card.art_kind
	art.owned = owned
	art.rare = is_rare
	art.anchor_left = 0.5
	art.anchor_right = 0.5
	art.offset_left = -ART_SIZE.x / 2.0
	art.offset_right = ART_SIZE.x / 2.0
	art.offset_top = 12.0
	art.offset_bottom = 12.0 + ART_SIZE.y
	art.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tile.add_child(art)
	var name_label := Label.new()
	name_label.anchor_right = 1.0
	name_label.anchor_top = 1.0
	name_label.anchor_bottom = 1.0
	name_label.offset_left = 6.0
	name_label.offset_right = -6.0
	name_label.offset_top = -48.0
	name_label.offset_bottom = -8.0
	name_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 19)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if owned:
		name_label.text = card.display_name
		name_label.add_theme_color_override("font_color", Color(0.10, 0.25, 0.50))
	else:
		name_label.text = "???"
		name_label.add_theme_color_override("font_color", Color(0.65, 0.70, 0.80))
	tile.add_child(name_label)
	tile.pressed.connect(_on_tile_pressed.bind(card.card_id))
	return tile


func _tile_style(owned: bool, is_rare: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(14)
	if not owned:
		style.bg_color = Color(0.16, 0.22, 0.35, 0.88)
		style.border_color = Color(0.35, 0.45, 0.62, 0.80)
		style.set_border_width_all(2)
	elif is_rare:
		style.bg_color = Color(1.0, 0.93, 0.72, 0.97)
		style.border_color = Color(0.92, 0.62, 0.08)
		style.set_border_width_all(4)
	else:
		style.bg_color = Color(0.96, 0.97, 0.99, 0.94)
		style.border_color = Color(0.72, 0.78, 0.88, 0.90)
		style.set_border_width_all(2)
	return style


func _on_tile_pressed(card_id: String) -> void:
	if not _game_state.has_card(card_id):
		if _tiles.has(card_id):
			UIFeedback.shake(_tiles[card_id])
		return
	_show_detail(_cards_by_id[card_id])


func _show_detail(card: CardData) -> void:
	var is_rare := card.rarity == CardData.RARITY_RARE
	detail_art.art_kind = card.art_kind
	detail_art.owned = true
	detail_art.rare = is_rare
	detail_name_label.text = card.display_name
	detail_rarity_label.text = "Carte rare" if is_rare else "Carte commune"
	var rarity_color := Color(0.92, 0.62, 0.08) if is_rare else Color(0.45, 0.55, 0.70)
	detail_rarity_label.add_theme_color_override("font_color", rarity_color)
	detail_description_label.text = card.description
	detail_art_panel.add_theme_stylebox_override("panel", _detail_panel_style(is_rare))
	collection_page.hide()
	detail_page.show()


func _detail_panel_style(is_rare: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(20)
	style.content_margin_left = 14.0
	style.content_margin_top = 14.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 14.0
	if is_rare:
		style.bg_color = Color(1.0, 0.94, 0.75, 0.97)
		style.border_color = Color(0.92, 0.62, 0.08)
		style.set_border_width_all(4)
	else:
		style.bg_color = Color(0.96, 0.97, 0.99, 0.94)
		style.border_color = Color(0.36, 0.67, 1.0, 0.9)
		style.set_border_width_all(2)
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
	_rebuild_tiles()
	_refresh_buy_state()
	UIFeedback.play_win(self)
	var center := buy_button.get_global_rect().get_center()
	UIFeedback.spawn_confetti(self, center)
	if picked.rarity == CardData.RARITY_RARE:
		UIFeedback.spawn_confetti(self, center + Vector2(-70.0, 0.0))
		UIFeedback.spawn_confetti(self, center + Vector2(70.0, 0.0))


func _unowned_cards() -> Array[CardData]:
	var pool: Array[CardData] = []
	for card in _catalog.cards:
		if not _game_state.has_card(card.card_id):
			pool.append(card)
	return pool


func _refresh_buy_state() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	count_label.text = "%d / %d cartes" % [_game_state.owned_card_count(), _catalog.cards.size()]
	var complete := _unowned_cards().is_empty()
	buy_button.disabled = complete or not _game_state.has_coins(3)
	buy_button.text = "Collection complète !" if complete else "Acheter une carte · 3"


func _on_coins_changed() -> void:
	coin_counter.set_coins(_game_state.gold_coins)
	_refresh_buy_state()


func _on_collection_back_pressed() -> void:
	back_pressed.emit()


func _on_detail_back_pressed() -> void:
	_show_collection_page()
