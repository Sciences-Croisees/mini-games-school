@tool
extends Control


@export var preview_columns := 4
@export var preview_grid_separation := 10
@export var preview_tile_min_size := Vector2(128, 164)
@export var preview_tile_separation := 4
@export var preview_thumb_min_size := Vector2(116, 104)
@export var preview_detail_offset := 24.0
@export var preview_detail_separation := 8
@export var preview_detail_thumb_height := 300
@export var close_text := "Fermer"

@export var preview_theme: Theme
@export var catalog: CardCollectionData

var _built := false
var _detail: PanelContainer


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	var bg := ColorRect.new()
	bg.color = preview_theme.get_color("bg", "CardPreview")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = preview_columns
	grid.add_theme_constant_override("h_separation", preview_grid_separation)
	grid.add_theme_constant_override("v_separation", preview_grid_separation)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	for card in catalog.cards:
		grid.add_child(_make_tile(card))


func _make_tile(card: CardData) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = preview_tile_min_size
	panel.add_theme_stylebox_override(
		"panel", preview_theme.get_stylebox(_tile_style_name(card.rarity), "CardPreview")
	)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", preview_tile_separation)
	panel.add_child(vbox)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = preview_thumb_min_size
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb.texture = card.artwork
	thumb.gui_input.connect(_on_thumb_input.bind(card))
	vbox.add_child(thumb)
	var name_label := Label.new()
	name_label.text = card.display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override(
		"font_size", preview_theme.get_font_size("label", "CardPreview")
	)
	name_label.add_theme_constant_override("outline_size", 0)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(name_label)
	var rarity_label := Label.new()
	rarity_label.text = card.rarity_label()
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.add_theme_font_size_override(
		"font_size", preview_theme.get_font_size("label", "CardPreview")
	)
	rarity_label.add_theme_constant_override("outline_size", 0)
	var rarity_color := preview_theme.get_color("rarity_common", "CardsUI")
	if card.rarity == CardData.Rarity.RARE:
		rarity_color = preview_theme.get_color("rarity_rare", "CardsUI")
	elif card.rarity == CardData.Rarity.INSOLITE:
		rarity_color = preview_theme.get_color("rarity_insolite", "CardsUI")
	rarity_label.add_theme_color_override("font_color", rarity_color)
	vbox.add_child(rarity_label)
	return panel


func _tile_style_name(rarity: CardData.Rarity) -> String:
	if rarity == CardData.Rarity.RARE:
		return "preview_tile_rare"
	if rarity == CardData.Rarity.INSOLITE:
		return "preview_tile_insolite"
	return "preview_tile_common"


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
	_detail.offset_left = preview_detail_offset
	_detail.offset_top = preview_detail_offset
	_detail.offset_right = -preview_detail_offset
	_detail.offset_bottom = -preview_detail_offset
	_detail.add_theme_stylebox_override(
		"panel", preview_theme.get_stylebox(_tile_style_name(card.rarity), "CardPreview")
	)
	add_child(_detail)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", preview_detail_separation)
	_detail.add_child(vbox)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = Vector2(0, preview_detail_thumb_height)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb.texture = card.artwork
	vbox.add_child(thumb)
	var name_label := _make_label(
		card.display_name,
		preview_theme.get_font_size("detail_name", "CardPreview"),
		Color.WHITE,
	)
	vbox.add_child(name_label)
	var rarity_color := preview_theme.get_color("rarity_common", "CardsUI")
	if card.rarity == CardData.Rarity.RARE:
		rarity_color = preview_theme.get_color("rarity_rare", "CardsUI")
	elif card.rarity == CardData.Rarity.INSOLITE:
		rarity_color = preview_theme.get_color("rarity_insolite", "CardsUI")
	vbox.add_child(
		_make_label(
			card.rarity_label(),
			preview_theme.get_font_size("detail_rarity", "CardPreview"),
			rarity_color,
		)
	)
	var desc := _make_label(
		card.description,
		preview_theme.get_font_size("detail_description", "CardPreview"),
		preview_theme.get_color("description", "CardPreview"),
	)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)
	var close_button := Button.new()
	close_button.text = close_text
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
