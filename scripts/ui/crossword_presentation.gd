class_name CrosswordPresentation
extends Resource

@export var cell_size := Vector2(40, 40)
@export var normal_color := Color.WHITE
@export var selected_color := Color(0.7, 0.85, 1.0)
@export var current_color := Color(1.0, 0.8, 0.3)
@export var hover_color := Color(0.88, 0.94, 1.0)
@export var incorrect_color := Color(1.0, 0.5, 0.5)
@export var success_pop_scale := 1.35
@export var success_flash_color := Color(1.6, 1.6, 1.6)
@export var success_letter_stagger := 0.05
@export var victory_pop_scale := 1.25
@export var victory_flash_color := Color(1.5, 1.3, 0.6)
@export var victory_wave_stagger := 0.04
@export var victory_end_delay := 0.6
