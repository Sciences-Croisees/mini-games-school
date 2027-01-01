class_name CardTile
extends Button

func initialize(
	card: CardData,
	owned: bool,
	index: int,
	presentation: CardsPresentation,
	cards_theme: Theme,
) -> void:
	var is_rare := card.rarity == CardData.Rarity.RARE
	var is_insolite := card.rarity == CardData.Rarity.INSOLITE
	custom_minimum_size = presentation.tile_min_size
	focus_mode = Control.FOCUS_NONE
	var style_name := _tile_style_name(owned, is_rare, is_insolite, false)
	var hover_style_name := _tile_style_name(owned, is_rare, is_insolite, true)
	add_theme_stylebox_override("normal", cards_theme.get_stylebox(style_name, "CardsUI"))
	add_theme_stylebox_override(
		"hover", cards_theme.get_stylebox(hover_style_name, "CardsUI")
	)
	add_theme_stylebox_override("pressed", cards_theme.get_stylebox(style_name, "CardsUI"))
	add_theme_stylebox_override("focus", cards_theme.get_stylebox(style_name, "CardsUI"))
	var art := CardArt.new()
	art.presentation = presentation
	art.texture = card.artwork
	art.shine_offset = float(index) * presentation.shine_offset_step
	art.owned = owned
	art.rare = is_rare
	art.anchor_left = 0.5
	art.anchor_right = 0.5
	art.offset_left = -presentation.art_size.x / 2.0
	art.offset_right = presentation.art_size.x / 2.0
	art.offset_top = presentation.art_offset_top
	art.offset_bottom = presentation.art_offset_top + presentation.art_size.y
	art.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(art)
	var name_label := Label.new()
	name_label.anchor_right = 1.0
	name_label.anchor_top = 1.0
	name_label.anchor_bottom = 1.0
	name_label.offset_left = presentation.name_label_offset_x
	name_label.offset_right = -presentation.name_label_offset_x
	name_label.offset_top = presentation.name_label_bottom_offset
	name_label.offset_bottom = -presentation.name_label_offset_x
	name_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override(
		"font_size", cards_theme.get_font_size("name_label", "CardsUI")
	)
	name_label.add_theme_constant_override("outline_size", 0)
	name_label.add_theme_color_override(
		"font_shadow_color", cards_theme.get_color("label_shadow", "CardsUI")
	)
	name_label.add_theme_constant_override(
		"shadow_offset_x", cards_theme.get_constant("name_shadow_offset", "CardsUI")
	)
	name_label.add_theme_constant_override(
		"shadow_offset_y", cards_theme.get_constant("name_shadow_offset", "CardsUI")
	)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if owned:
		name_label.text = card.display_name
		name_label.add_theme_color_override(
			"font_color", cards_theme.get_color("name_owned", "CardsUI")
		)
	else:
		name_label.text = presentation.unknown_card_text
		name_label.add_theme_color_override(
			"font_color", cards_theme.get_color("name_unowned", "CardsUI")
		)
	add_child(name_label)
func _tile_style_name(owned: bool, is_rare: bool, is_insolite: bool, hovered: bool) -> String:
	var suffix := "_hover" if hovered else ""
	if not owned:
		return "tile_unowned" + suffix
	if is_insolite:
		return "tile_insolite" + suffix
	if is_rare:
		return "tile_rare" + suffix
	return "tile_common" + suffix


