class_name CardsPresentation
extends Resource

@export var tile_min_size := Vector2(120, 154)
@export var art_size := Vector2(98, 82)
@export var tile_flip_stagger := 0.05
@export var tile_flip_duration := 0.34
@export var shine_offset_step := 0.47
@export var art_offset_top := 6.0
@export var name_label_offset_x := 6.0
@export var name_label_bottom_offset := -60.0
@export var unknown_card_text := "???"
@export var rarity_common_text := "Carte commune"
@export var rarity_rare_text := "Carte rare"
@export var rarity_insolite_text := "Carte insolite"
@export var detail_art_start_scale := 0.88
@export var detail_art_tilt := -0.045
@export var detail_art_pop_scale := 1.03
@export var detail_art_pop_duration := 0.20
@export var detail_art_settle_duration := 0.14
@export var detail_float_scale := 1.025
@export var detail_float_duration := 1.5
@export var reveal_shrink_duration := 0.16
@export var reveal_grow_duration := 0.34
@export var reveal_stretch_scale := 1.09
@export var reveal_stretch_duration := 0.17
@export var reveal_settle_duration := 0.20
@export var confetti_offset_left := Vector2(-80.0, 0.0)
@export var confetti_offset_right := Vector2(80.0, 0.0)
@export var count_format := "%d / %d cartes"
@export var buy_button_complete_text := "Collection complète !"
@export var buy_button_buy_format := "Acheter une carte · %d"

@export_group("Artwork")
@export var unowned_tint := Color(0.10, 0.14, 0.24, 0.88)
@export_range(0.1, 1.0) var artwork_fit := 0.96
@export_range(0.01, 10.0) var shine_speed := 0.42
@export_range(0.01, 10.0) var shine_interval := 3.1
@export_range(0.01, 10.0) var shine_duration := 0.65
@export_range(0.0, 1.0) var shine_opacity := 0.15
@export_range(0.01, 10.0) var glint_speed := 0.5
@export_range(0.01, 10.0) var glint_interval := 1.6
@export_range(0.01, 10.0) var glint_duration := 0.35
