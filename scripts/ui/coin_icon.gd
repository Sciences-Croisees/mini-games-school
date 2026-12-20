class_name CoinIcon
extends Control

const RIM_COLOR := Color(0.78, 0.52, 0.05)
const FACE_COLOR := Color(1.0, 0.78, 0.20)
const LIGHT_COLOR := Color(1.0, 0.87, 0.40)
const STAR_COLOR := Color(0.90, 0.60, 0.08)
const STAR_LIGHT_COLOR := Color(1.0, 0.84, 0.34)
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.18)
const GLINT_COLOR := Color(1.0, 1.0, 1.0, 0.9)

var _time := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(30, 30)
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 2.0
	draw_set_transform(center + Vector2(0.0, radius * 0.82), 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, radius * 0.82, SHADOW_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(center, radius, RIM_COLOR)
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * (radius - 1.5), center + direction * (radius - 4.5), Color(RIM_COLOR, 0.7), 1.5)
	draw_circle(center, radius - 3.0, FACE_COLOR)
	draw_circle(center + Vector2(-radius * 0.14, -radius * 0.14), radius - 6.0, LIGHT_COLOR)
	draw_arc(center, radius - 7.0, 0.0, TAU, 48, Color(0.88, 0.62, 0.10), 2.0)
	draw_circle(center + Vector2(-radius * 0.38, -radius * 0.42), radius * 0.20, Color(1.0, 1.0, 1.0, 0.35))
	_draw_star(center, radius - 9.0, _time * 0.6, STAR_LIGHT_COLOR, Vector2(-1.0, -1.0))
	_draw_star(center, radius - 9.0, _time * 0.6, STAR_COLOR, Vector2.ZERO)
	_draw_glint(center, radius)


func _draw_star(center: Vector2, star_radius: float, angle_offset: float, color: Color, offset: Vector2) -> void:
	var star := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI / 2.0 + angle_offset
		var point_radius := star_radius * (1.0 if i % 2 == 0 else 0.45)
		star.append(center + offset + Vector2(cos(angle), sin(angle)) * point_radius)
	draw_colored_polygon(star, color)


func _draw_glint(center: Vector2, radius: float) -> void:
	var phase := fmod(_time * 0.45, 1.6)
	if phase >= 0.35:
		return
	var t := phase / 0.35
	var glint_size := radius * 0.34 * sin(t * PI)
	if glint_size <= 0.5:
		return
	var glint_center := center + Vector2(radius * 0.48, -radius * 0.48)
	var sparkle := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI / 2.0
		var point_radius := glint_size * (1.0 if i % 2 == 0 else 0.28)
		sparkle.append(glint_center + Vector2(cos(angle), sin(angle)) * point_radius)
	draw_colored_polygon(sparkle, Color(GLINT_COLOR, 1.0 - t))
