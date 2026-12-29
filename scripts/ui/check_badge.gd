class_name CheckBadge
extends Control

const BADGE_COLOR := Color(0.25, 0.75, 0.35)
const CHECK_COLOR := Color.WHITE
const BADGE_SIZE := 36
const CHECK_WIDTH := 5.0
const CHECK_OFFSETS: Array[Vector2] = [Vector2(-9, 0), Vector2(-3, 6), Vector2(10, -7)]


func _init() -> void:
	custom_minimum_size = Vector2(BADGE_SIZE, BADGE_SIZE)
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, minf(size.x, size.y) / 2.0, BADGE_COLOR)
	var check := PackedVector2Array()
	for offset in CHECK_OFFSETS:
		check.append(center + offset)
	draw_polyline(check, CHECK_COLOR, CHECK_WIDTH, true)
