class_name CardArt
extends Control

@export var presentation: CardsPresentation

var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
var owned := true
var rare := false
var shine_offset := 0.0
var _time := 0.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true

func _process(delta: float) -> void:
	if not is_visible_in_tree() or not owned:
		return
	_time += delta
	queue_redraw()

func _draw() -> void:
	if texture == null or presentation == null:
		return
	_draw_texture_fit(Color.WHITE if owned else presentation.unowned_tint)
	if owned:
		_draw_shine()
		if rare:
			_draw_glint(size / 2.0, minf(size.x, size.y) / 2.0 * 0.84)

func _draw_texture_fit(modulate: Color) -> void:
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0 or size.x <= 0.0 or size.y <= 0.0:
		return
	var fit := minf(size.x / texture_size.x, size.y / texture_size.y) * presentation.artwork_fit
	var draw_size := texture_size * fit
	var rect := Rect2((size - draw_size) / 2.0, draw_size)
	draw_texture_rect(texture, rect, false, modulate)


func _draw_shine() -> void:
	var cycle := fmod(_time * presentation.shine_speed + shine_offset, presentation.shine_interval)
	if cycle >= presentation.shine_duration:
		return
	var t := cycle / presentation.shine_duration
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
			Color(1.0, 1.0, 1.0, presentation.shine_opacity * sweep * (1.0 - float(i) / float(strips) * 0.85))
		)


func _draw_glint(center: Vector2, radius: float) -> void:
	var phase := fmod(_time * presentation.glint_speed, presentation.glint_interval)
	if phase >= presentation.glint_duration:
		return
	var t := phase / presentation.glint_duration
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
