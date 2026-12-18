class_name CheckBadge
extends Control

const BADGE_COLOR := Color(0.25, 0.75, 0.35)
const CHECK_COLOR := Color.WHITE


func _init() -> void:
	custom_minimum_size = Vector2(36, 36)
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, minf(size.x, size.y) / 2.0, BADGE_COLOR)
	var check := PackedVector2Array([
		center + Vector2(-9, 0),
		center + Vector2(-3, 6),
		center + Vector2(10, -7),
	])
	draw_polyline(check, CHECK_COLOR, 5.0, true)
