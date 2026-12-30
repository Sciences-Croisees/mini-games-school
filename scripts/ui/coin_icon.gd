class_name CoinIcon
extends Control

const SHINE_INTERVAL := 3.0
const SHINE_DURATION := 0.7

var _time := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(34, 34)
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 2.0
	var rim_dark := get_theme_color("rim_dark", "CoinIcon")
	var rim_light := get_theme_color("rim_light", "CoinIcon")
	var face_dark := get_theme_color("face_dark", "CoinIcon")
	var face_light := get_theme_color("face_light", "CoinIcon")
	var star_dark := get_theme_color("star_dark", "CoinIcon")
	var star_light := get_theme_color("star_light", "CoinIcon")
	var shadow_color := get_theme_color("shadow", "CoinIcon")
	draw_set_transform(center + Vector2(0.0, radius * 0.86), 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, radius * 0.85, shadow_color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_hexagon(center, radius, rim_dark)
	_draw_hexagon(center + Vector2(0.0, -radius * 0.08), radius * 0.94, rim_light)
	_draw_hexagon(center, radius * 0.78, face_dark)
	_draw_hexagon(center + Vector2(0.0, -radius * 0.10), radius * 0.72, face_light)
	_draw_star(center, radius * 0.42, star_dark, Vector2(0.0, radius * 0.07))
	_draw_star(center, radius * 0.42, star_light, Vector2.ZERO)
	_draw_shine(center, radius)
	_draw_glint(center, radius)


func _hexagon_points(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 6:
		var angle := TAU * float(i) / 6.0 + PI / 6.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points


func _draw_hexagon(center: Vector2, radius: float, color: Color) -> void:
	draw_colored_polygon(_hexagon_points(center, radius), color)


func _draw_star(center: Vector2, star_radius: float, color: Color, offset: Vector2) -> void:
	var star := PackedVector2Array()
	for i in 10:
		var angle := TAU * float(i) / 10.0 - PI / 2.0
		var point_radius := star_radius * (1.0 if i % 2 == 0 else 0.48)
		star.append(center + offset + Vector2(cos(angle), sin(angle)) * point_radius)
	draw_colored_polygon(star, color)


func _draw_shine(center: Vector2, radius: float) -> void:
	var phase := fmod(_time, SHINE_INTERVAL)
	if phase >= SHINE_DURATION:
		return
	var t := phase / SHINE_DURATION
	var band_x := lerpf(-radius * 1.3, radius * 1.3, t)
	var fade := sin(t * PI)
	var step := 3.0
	var x := -radius
	while x < radius:
		var local_x := x
		var half_height := sqrt(maxf(radius * radius - local_x * local_x, 0.0)) * 0.92
		var distance := absf(local_x - band_x)
		var alpha := clampf(1.0 - distance / (radius * 0.55), 0.0, 1.0) * 0.40 * fade
		if alpha > 0.01 and half_height > 0.0:
			draw_rect(
				Rect2(center.x + local_x, center.y - half_height, step, half_height * 2.0),
				Color(1.0, 1.0, 1.0, alpha),
			)
		x += step


func _draw_glint(center: Vector2, radius: float) -> void:
	var phase := fmod(_time, SHINE_INTERVAL)
	if phase < SHINE_DURATION * 0.55 or phase > SHINE_DURATION * 1.15:
		return
	var t := (phase - SHINE_DURATION * 0.55) / (SHINE_DURATION * 0.6)
	var glint_size := radius * 0.30 * sin(t * PI)
	if glint_size <= 0.5:
		return
	var glint_center := center + Vector2(-radius * 0.42, -radius * 0.46)
	var sparkle := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI / 2.0
		var point_radius := glint_size * (1.0 if i % 2 == 0 else 0.28)
		sparkle.append(glint_center + Vector2(cos(angle), sin(angle)) * point_radius)
	draw_colored_polygon(sparkle, Color(1.0, 1.0, 1.0, 0.9 * sin(t * PI)))
