class_name CoinIcon
extends Control

const RIM_COLOR := Color(0.85, 0.58, 0.08)
const FACE_COLOR := Color(1.0, 0.78, 0.20)
const INNER_COLOR := Color(1.0, 0.86, 0.38)
const STAR_COLOR := Color(0.92, 0.62, 0.08)
const HIGHLIGHT_COLOR := Color(1.0, 1.0, 1.0, 0.55)


func _init() -> void:
	custom_minimum_size = Vector2(34, 34)
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 2.0
	draw_circle(center, radius, RIM_COLOR)
	draw_circle(center, radius - 3.0, FACE_COLOR)
	draw_circle(center, radius - 7.0, INNER_COLOR)
	draw_arc(center, radius - 7.0, 0.0, TAU, 48, STAR_COLOR, 2.0)
	var star := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI / 2.0
		var star_radius := (radius - 9.0) * (1.0 if i % 2 == 0 else 0.45)
		star.append(center + Vector2(cos(angle), sin(angle)) * star_radius)
	draw_colored_polygon(star, STAR_COLOR)
	draw_circle(center + Vector2(-radius * 0.35, -radius * 0.35), radius * 0.20, HIGHLIGHT_COLOR)
