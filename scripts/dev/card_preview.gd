@tool
extends Control

const CATALOG_PATH := "res://data/cards_collection.tres"
const PREVIEW_BG_COLOR := Color(0.10, 0.20, 0.38)
const PREVIEW_COLUMNS := 4
const PREVIEW_GRID_SEPARATION := 10
const PREVIEW_TILE_MIN_SIZE := Vector2(128, 164)
const PREVIEW_TILE_SEPARATION := 4
const PREVIEW_THUMB_MIN_SIZE := Vector2(116, 104)
const PREVIEW_LABEL_FONT_SIZE := 13
const PREVIEW_TILE_CORNER_RADIUS := 10
const PREVIEW_TILE_MARGIN := 6.0
const PREVIEW_TILE_COMMON_BG_COLOR := Color(0.14, 0.24, 0.44)
const PREVIEW_TILE_RARE_BG_COLOR := Color(0.30, 0.22, 0.07)
const PREVIEW_TILE_INSOLITE_BG_COLOR := Color(0.28, 0.15, 0.46)
const PREVIEW_TILE_COMMON_BORDER_COLOR := Color(0.48, 0.70, 0.96)
const PREVIEW_TILE_BORDER_WIDTH_RARE := 3
const PREVIEW_TILE_BORDER_WIDTH := 2
const PREVIEW_DETAIL_OFFSET := 24.0
const PREVIEW_DETAIL_SEPARATION := 8
const PREVIEW_DETAIL_THUMB_HEIGHT := 300
const PREVIEW_DETAIL_NAME_FONT_SIZE := 26
const PREVIEW_DETAIL_RARITY_FONT_SIZE := 18
const PREVIEW_DETAIL_DESCRIPTION_FONT_SIZE := 17
const PREVIEW_DESCRIPTION_COLOR := Color(0.92, 0.95, 1.0)
const CLOSE_TEXT := "Fermer"

var _built := false
var _detail: PanelContainer


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	var catalog := load(CATALOG_PATH) as CardCollectionData
	if catalog == null:
		return
	var bg := ColorRect.new()
	bg.color = PREVIEW_BG_COLOR
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = PREVIEW_COLUMNS
	grid.add_theme_constant_override("h_separation", PREVIEW_GRID_SEPARATION)
	grid.add_theme_constant_override("v_separation", PREVIEW_GRID_SEPARATION)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	for card in catalog.cards:
		grid.add_child(_make_tile(card))


func _make_tile(card: CardData) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = PREVIEW_TILE_MIN_SIZE
	panel.add_theme_stylebox_override("panel", _tile_style(card.rarity))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", PREVIEW_TILE_SEPARATION)
	panel.add_child(vbox)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = PREVIEW_THUMB_MIN_SIZE
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if card.art_texture_path != "" and ResourceLoader.exists(card.art_texture_path):
		thumb.texture = load(card.art_texture_path) as Texture2D
	thumb.gui_input.connect(_on_thumb_input.bind(card))
	vbox.add_child(thumb)
	var name_label := Label.new()
	name_label.text = card.display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", PREVIEW_LABEL_FONT_SIZE)
	name_label.add_theme_constant_override("outline_size", 0)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(name_label)
	var rarity_label := Label.new()
	rarity_label.text = "rare" if card.rarity == CardData.RARITY_RARE else "commune"
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.add_theme_font_size_override("font_size", PREVIEW_LABEL_FONT_SIZE)
	rarity_label.add_theme_constant_override("outline_size", 0)
	var rarity_color := CardData.RARITY_COMMON_COLOR
	if card.rarity == CardData.RARITY_RARE:
		rarity_color = CardData.RARITY_RARE_COLOR
	rarity_label.add_theme_color_override("font_color", rarity_color)
	vbox.add_child(rarity_label)
	return panel


func _tile_style(rarity: String) -> StyleBoxFlat:
	var is_rare := rarity == CardData.RARITY_RARE
	var is_insolite := rarity == CardData.RARITY_INSOLITE
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(PREVIEW_TILE_CORNER_RADIUS)
	style.content_margin_left = PREVIEW_TILE_MARGIN
	style.content_margin_top = PREVIEW_TILE_MARGIN
	style.content_margin_right = PREVIEW_TILE_MARGIN
	style.content_margin_bottom = PREVIEW_TILE_MARGIN
	style.bg_color = (
		PREVIEW_TILE_INSOLITE_BG_COLOR
		if is_insolite
		else PREVIEW_TILE_RARE_BG_COLOR
		if is_rare
		else PREVIEW_TILE_COMMON_BG_COLOR
	)
	style.border_color = (
		CardData.TILE_INSOLITE_BORDER_COLOR
		if is_insolite
		else CardData.TILE_RARE_BORDER_COLOR
		if is_rare
		else PREVIEW_TILE_COMMON_BORDER_COLOR
	)
	style.set_border_width_all(
		PREVIEW_TILE_BORDER_WIDTH_RARE if is_rare else PREVIEW_TILE_BORDER_WIDTH
	)
	return style


func _on_thumb_input(event: InputEvent, card: CardData) -> void:
	if event is InputEventMouseButton:
		var press := event as InputEventMouseButton
		if press.pressed and press.button_index == MOUSE_BUTTON_LEFT:
			_show_detail(card)


func _show_detail(card: CardData) -> void:
	if _detail != null:
		_detail.queue_free()
	_detail = PanelContainer.new()
	_detail.set_anchors_preset(Control.PRESET_FULL_RECT)
	_detail.offset_left = PREVIEW_DETAIL_OFFSET
	_detail.offset_top = PREVIEW_DETAIL_OFFSET
	_detail.offset_right = -PREVIEW_DETAIL_OFFSET
	_detail.offset_bottom = -PREVIEW_DETAIL_OFFSET
	_detail.add_theme_stylebox_override("panel", _tile_style(card.rarity))
	add_child(_detail)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", PREVIEW_DETAIL_SEPARATION)
	_detail.add_child(vbox)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = Vector2(0, PREVIEW_DETAIL_THUMB_HEIGHT)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if card.art_texture_path != "" and ResourceLoader.exists(card.art_texture_path):
		thumb.texture = load(card.art_texture_path) as Texture2D
	vbox.add_child(thumb)
	var name_label := _make_label(card.display_name, PREVIEW_DETAIL_NAME_FONT_SIZE, Color.WHITE)
	vbox.add_child(name_label)
	var rarity_color := CardData.RARITY_COMMON_COLOR
	if card.rarity == CardData.RARITY_RARE:
		rarity_color = CardData.RARITY_RARE_COLOR
	vbox.add_child(_make_label(card.rarity, PREVIEW_DETAIL_RARITY_FONT_SIZE, rarity_color))
	var desc := _make_label(
		card.description,
		PREVIEW_DETAIL_DESCRIPTION_FONT_SIZE,
		PREVIEW_DESCRIPTION_COLOR,
	)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)
	var close_button := Button.new()
	close_button.text = CLOSE_TEXT
	close_button.pressed.connect(_close_detail)
	vbox.add_child(close_button)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_color_override("font_color", color)
	return label


func _close_detail() -> void:
	if _detail != null:
		_detail.queue_free()
		_detail = null
