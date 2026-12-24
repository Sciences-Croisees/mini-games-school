class_name CardArt
extends Control

var art_kind: int = 0
var owned := true
var rare := false
var texture: Texture2D
var shine_offset := 0.0
var _time := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 * 0.84
	if texture != null:
		if owned:
			_draw_texture_fit(Color.WHITE)
			_draw_shine()
			if rare:
				_draw_glint(center, radius)
		else:
			_draw_texture_fit(Color(0.10, 0.14, 0.24, 0.88))
		return
	if not owned:
		_draw_unowned(center, radius)
		return
	match art_kind:
		CardData.ART_PERIODIC_TABLE:
			_draw_periodic(center, radius)
		CardData.ART_DNA:
			_draw_dna(center, radius)
		CardData.ART_ATOM:
			_draw_atom(center, radius)
		CardData.ART_WATER:
			_draw_water(center, radius)
		CardData.ART_LEAF:
			_draw_leaf(center, radius)
		CardData.ART_PLANET:
			_draw_planet(center, radius)
		CardData.ART_MAGNET:
			_draw_magnet(center, radius)
		CardData.ART_HEART:
			_draw_heart(center, radius)
		CardData.ART_FORCES:
			_draw_forces(center, radius)
		CardData.ART_FORMULA:
			_draw_formula(center, radius)
	if rare:
		_draw_glint(center, radius)


func _draw_texture_fit(modulate: Color) -> void:
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0 or size.x <= 0.0 or size.y <= 0.0:
		return
	var fit := minf(size.x / texture_size.x, size.y / texture_size.y) * 0.96
	var draw_size := texture_size * fit
	var rect := Rect2((size - draw_size) / 2.0, draw_size)
	draw_texture_rect(texture, rect, false, modulate)


func _draw_shine() -> void:
	var cycle := fmod(_time * 0.42 + shine_offset, 3.1)
	if cycle >= 0.65:
		return
	var t := cycle / 0.65
	var sweep := sin(t * PI)
	var band_width := size.x * 0.30
	var band_x := lerpf(-band_width * 1.4, size.x + band_width * 0.4, t)
	var slant := size.y * 0.22
	var strips := 6
	for i in strips:
		var strip_offset := band_x + band_width * float(i) / float(strips)
		var strip_width := band_width / float(strips)
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(strip_offset, -4.0),
				Vector2(strip_offset + strip_width, -4.0),
				Vector2(strip_offset + strip_width + slant, size.y + 4.0),
				Vector2(strip_offset + slant, size.y + 4.0),
			]),
			Color(1.0, 1.0, 1.0, 0.15 * sweep * (1.0 - float(i) / float(strips) * 0.85))
		)


func _draw_unowned(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, Color(0.32, 0.36, 0.44))
	draw_circle(center, radius * 0.78, Color(0.42, 0.47, 0.56))
	var font := get_theme_default_font()
	var font_size := int(radius * 1.1)
	var text := "?"
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(
		font,
		center + Vector2(-text_width / 2.0, font_size * 0.36),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		Color.WHITE,
	)


func _draw_periodic(center: Vector2, radius: float) -> void:
	var palette := [
		Color(0.20, 0.78, 0.72), Color(1.0, 0.62, 0.25), Color(0.65, 0.45, 0.95),
		Color(0.45, 0.85, 0.45), Color(0.98, 0.45, 0.65), Color(0.35, 0.65, 1.0),
		Color(1.0, 0.85, 0.30), Color(0.55, 0.85, 0.95), Color(0.95, 0.70, 0.30),
		Color(0.70, 0.90, 0.55), Color(0.45, 0.55, 1.0), Color(1.0, 0.55, 0.45),
	]
	var cols := 4
	var rows := 3
	var gap := radius * 0.10
	var cell := (radius * 2.0 - gap * float(cols - 1)) / float(cols)
	var origin := center - Vector2(
		radius,
		radius,
	) + Vector2(0.0, (radius * 2.0 - (cell * rows + gap * (rows - 1))) / 2.0)
	for row in rows:
		for col in cols:
			var index := row * cols + col
			var rect := Rect2(
				origin.x + float(col) * (cell + gap),
				origin.y + float(row) * (cell + gap),
				cell,
				cell,
			)
			var color: Color = palette[index % palette.size()]
			if index == 5:
				color = Color(1.0, 0.78, 0.20)
			draw_rect(rect.grow(-cell * 0.06), color, true)
			draw_rect(rect.grow(-cell * 0.06), Color(1.0, 1.0, 1.0, 0.35), false, 2.0)


func _draw_dna(center: Vector2, radius: float) -> void:
	var left_points := PackedVector2Array()
	var right_points := PackedVector2Array()
	var rung_tops: Array[Vector2] = []
	var rung_bottoms: Array[Vector2] = []
	var x := -radius
	while x <= radius:
		var angle := x * 0.055 + _time * 2.0
		var offset_y := sin(angle) * radius * 0.42
		left_points.append(Vector2(center.x + x, center.y + offset_y))
		right_points.append(Vector2(center.x + x, center.y - offset_y))
		if int((x + radius) / (radius * 0.38)) % 1 == 0:
			rung_tops.append(Vector2(center.x + x, center.y + offset_y))
			rung_bottoms.append(Vector2(center.x + x, center.y - offset_y))
		x += radius * 0.08
	for i in rung_tops.size():
		draw_line(rung_tops[i], rung_bottoms[i], Color(1.0, 1.0, 1.0, 0.75), 3.0)
	draw_polyline(left_points, Color(0.20, 0.85, 0.78), 4.0, true)
	draw_polyline(right_points, Color(1.0, 0.45, 0.65), 4.0, true)


func _draw_atom(center: Vector2, radius: float) -> void:
	var orbit_colors := [Color(0.35, 0.70, 1.0), Color(1.0, 0.55, 0.45), Color(0.45, 0.90, 0.55)]
	for k in 3:
		var rotation := float(k) * PI / 3.0
		draw_set_transform(center, rotation, Vector2(1.0, 0.38))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, orbit_colors[k], 3.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var electron_angle := _time * 1.4 + float(k) * 2.1
		var local_point := Vector2(
			cos(electron_angle) * radius,
			sin(electron_angle) * radius * 0.38,
		)
		draw_circle(center + local_point.rotated(rotation), radius * 0.13, Color(1.0, 0.82, 0.30))
	draw_circle(center, radius * 0.24, Color(1.0, 0.78, 0.20))
	draw_circle(center, radius * 0.16, Color(1.0, 0.88, 0.42))


func _draw_water(center: Vector2, radius: float) -> void:
	var drop := PackedVector2Array([
		center + Vector2(0.0, -radius * 0.95),
		center + Vector2(radius * 0.52, radius * 0.05),
		center + Vector2(radius * 0.62, radius * 0.45),
		center + Vector2(radius * 0.30, radius * 0.82),
		center + Vector2(-radius * 0.30, radius * 0.82),
		center + Vector2(-radius * 0.62, radius * 0.45),
		center + Vector2(-radius * 0.52, radius * 0.05),
	])
	draw_colored_polygon(drop, Color(0.25, 0.62, 0.95))
	var drop_bottom := center + Vector2(0.0, radius * 0.38)
	draw_circle(drop_bottom, radius * 0.58, Color(0.35, 0.72, 1.0))
	draw_circle(
		center + Vector2(-radius * 0.24, radius * 0.05),
		radius * 0.16,
		Color(1.0, 1.0, 1.0, 0.55),
	)


func _draw_leaf(center: Vector2, radius: float) -> void:
	var leaf_color := Color(0.30, 0.78, 0.38)
	var vein_color := Color(0.12, 0.45, 0.20)
	draw_set_transform(center, -0.6, Vector2(1.0, 0.55))
	draw_circle(Vector2.ZERO, radius * 0.85, leaf_color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tip := center + Vector2(radius * 0.68, -radius * 0.52)
	var base := center + Vector2(-radius * 0.68, radius * 0.52)
	draw_line(base, tip, vein_color, 4.0, true)
	for step in range(1, 5):
		var t := float(step) / 5.0
		var point := base.lerp(tip, t)
		var side := Vector2(radius * 0.34, radius * 0.34)
		draw_line(point, point + side, vein_color, 2.5, true)
		draw_line(point, point + Vector2(side.y, -side.x), vein_color, 2.5, true)
	draw_circle(
		center + Vector2(-radius * 0.62, radius * 0.72),
		radius * 0.10,
		Color(0.55, 0.38, 0.20),
	)


func _draw_planet(center: Vector2, radius: float) -> void:
	var ring_radius := radius * 1.30
	draw_set_transform(center, -0.35, Vector2(1.0, 0.32))
	draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 64, Color(1.0, 0.78, 0.30), radius * 0.20, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(center, radius * 0.72, Color(0.20, 0.72, 0.85))
	draw_circle(
		center + Vector2(-radius * 0.22, -radius * 0.22),
		radius * 0.34,
		Color(0.45, 0.88, 0.95),
	)
	draw_circle(
		center + Vector2(radius * 0.28, radius * 0.25),
		radius * 0.13,
		Color(0.12, 0.55, 0.72),
	)
	draw_set_transform(center, -0.35, Vector2(1.0, 0.32))
	draw_arc(
		Vector2.ZERO,
		ring_radius,
		0.05,
		PI - 0.05,
		32,
		Color(1.0, 0.88, 0.45),
		radius * 0.20,
		true,
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_magnet(center: Vector2, radius: float) -> void:
	var arc_center := center + Vector2(0.0, -radius * 0.12)
	var arc_radius := radius * 0.58
	draw_arc(arc_center, arc_radius, PI, TAU, 48, Color(0.92, 0.25, 0.25), radius * 0.36, true)
	var tip_width := radius * 0.36
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var tip_x: float = arc_center.x + side * arc_radius
		var tip_rect := Rect2(tip_x - tip_width / 2.0, arc_center.y, tip_width, radius * 0.42)
		draw_rect(tip_rect, Color(0.82, 0.86, 0.92), true)
		draw_rect(
			Rect2(tip_rect.position, Vector2(tip_width, radius * 0.14)),
			Color(0.45, 0.50, 0.58),
			true,
		)


func _draw_heart(center: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	var steps := 40
	for i in steps + 1:
		var t := TAU * float(i) / float(steps)
		var x := 16.0 * pow(sin(t), 3.0)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		points.append(center + Vector2(x, -y) * (radius / 17.0) + Vector2(0.0, radius * 0.08))
	draw_colored_polygon(points, Color(0.94, 0.30, 0.38))
	draw_circle(
		center + Vector2(-radius * 0.34, -radius * 0.30),
		radius * 0.16,
		Color(1.0, 1.0, 1.0, 0.45),
	)


func _draw_forces(center: Vector2, radius: float) -> void:
	draw_rect(
		Rect2(
			center - Vector2(radius * 0.26, radius * 0.26),
			Vector2(radius * 0.52, radius * 0.52),
		),
		Color(0.92, 0.94, 0.97),
		true,
	)
	draw_rect(
		Rect2(
			center - Vector2(radius * 0.26, radius * 0.26),
			Vector2(radius * 0.52, radius * 0.52),
		),
		Color(0.25, 0.35, 0.55),
		false,
		3.0,
	)
	var directions := [
		[Vector2.RIGHT, Color(0.95, 0.35, 0.30)],
		[Vector2.LEFT, Color(0.30, 0.65, 1.0)],
		[Vector2.UP, Color(0.35, 0.85, 0.45)],
		[Vector2.DOWN, Color(1.0, 0.70, 0.25)],
	]
	for entry in directions:
		var direction: Vector2 = entry[0]
		var color: Color = entry[1]
		var start := center + direction * radius * 0.30
		var end := center + direction * radius * 0.88
		draw_line(start, end, color, 5.0, true)
		var tip := end
		var back := end - direction * radius * 0.22
		var side := Vector2(-direction.y, direction.x) * radius * 0.13
		draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), color)


func _draw_formula(center: Vector2, radius: float) -> void:
	var font := get_theme_default_font()
	var font_size := int(radius * 0.95)
	var text := "E=mc²"
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := center + Vector2(-text_width / 2.0, font_size * 0.35)
	draw_string(
		font,
		baseline + Vector2(2.0, 3.0),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		Color(0.20, 0.16, 0.02),
	)
	draw_string(
		font,
		baseline,
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		Color(1.0, 0.78, 0.20),
	)
	var swoosh := PackedVector2Array()
	for i in 17:
		var t := float(i) / 16.0
		swoosh.append(
			center
			+ Vector2(
				lerpf(-radius * 0.78, radius * 0.78, t),
				radius * 0.52 + sin(t * PI) * radius * 0.10,
			)
		)
	draw_polyline(swoosh, Color(1.0, 0.85, 0.35), 4.0, true)


func _draw_glint(center: Vector2, radius: float) -> void:
	var phase := fmod(_time * 0.5, 1.6)
	if phase >= 0.35:
		return
	var t := phase / 0.35
	var glint_size := radius * 0.34 * sin(t * PI)
	if glint_size <= 0.5:
		return
	var glint_center := center + Vector2(-radius * 0.48, -radius * 0.52)
	var sparkle := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI / 2.0
		var point_radius := glint_size * (1.0 if i % 2 == 0 else 0.28)
		sparkle.append(glint_center + Vector2(cos(angle), sin(angle)) * point_radius)
	draw_colored_polygon(sparkle, Color(1.0, 1.0, 1.0, 0.9 * sin(t * PI)))
