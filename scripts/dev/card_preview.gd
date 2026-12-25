@tool
extends Control

const CATALOG_PATH := "res://data/cards_collection.tres"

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
	bg.color = Color(0.10, 0.20, 0.38)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	for card in catalog.cards:
		grid.add_child(_make_tile(card))


func _make_tile(card: CardData) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(128, 164)
	panel.add_theme_stylebox_override("panel", _tile_style(card.rarity))
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = Vector2(116, 104)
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
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_constant_override("outline_size", 0)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(name_label)
	var rarity_label := Label.new()
	rarity_label.text = "rare" if card.rarity == CardData.RARITY_RARE else "commune"
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.add_theme_font_size_override("font_size", 13)
	rarity_label.add_theme_constant_override("outline_size", 0)
	var rarity_color := Color(
		1.0,
		0.78,
		0.25,
	) if card.rarity == CardData.RARITY_RARE else Color(0.62, 0.76, 0.92)
	rarity_label.add_theme_color_override("font_color", rarity_color)
	vbox.add_child(rarity_label)
	return panel


func _tile_style(rarity: String) -> StyleBoxFlat:
	var is_rare := rarity == CardData.RARITY_RARE
	var is_insolite := rarity == CardData.RARITY_INSOLITE
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(10)
	style.content_margin_left = 6.0
	style.content_margin_top = 6.0
	style.content_margin_right = 6.0
	style.content_margin_bottom = 6.0
	style.bg_color = Color(0.28, 0.15, 0.46) if is_insolite else Color(
		0.30, 0.22, 0.07
	) if is_rare else Color(0.14, 0.24, 0.44)
	style.border_color = Color(0.78, 0.52, 1.0) if is_insolite else Color(
		1.0, 0.78, 0.22
	) if is_rare else Color(0.48, 0.70, 0.96)
	style.set_border_width_all(3 if is_rare else 2)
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
	_detail.offset_left = 24.0
	_detail.offset_top = 24.0
	_detail.offset_right = -24.0
	_detail.offset_bottom = -24.0
	_detail.add_theme_stylebox_override("panel", _tile_style(card.rarity))
	add_child(_detail)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_detail.add_child(vbox)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = Vector2(0, 300)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if card.art_texture_path != "" and ResourceLoader.exists(card.art_texture_path):
		thumb.texture = load(card.art_texture_path) as Texture2D
	vbox.add_child(thumb)
	var name_label := _make_label(card.display_name, 26, Color.WHITE)
	vbox.add_child(name_label)
	var rarity_color := Color(
		1.0,
		0.78,
		0.25,
	) if card.rarity == CardData.RARITY_RARE else Color(0.62, 0.76, 0.92)
	vbox.add_child(_make_label(card.rarity, 18, rarity_color))
	var desc := _make_label(card.description, 17, Color(0.92, 0.95, 1.0))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)
	var close_button := Button.new()
	close_button.text = "Fermer"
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
