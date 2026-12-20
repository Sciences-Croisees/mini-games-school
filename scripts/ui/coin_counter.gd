class_name CoinCounter
extends HBoxContainer

var _label: Label


func _init() -> void:
	alignment = ALIGNMENT_CENTER
	add_theme_constant_override("separation", 6)
	var icon := CoinIcon.new()
	add_child(icon)
	_label = Label.new()
	_label.text = "0"
	_label.add_theme_font_size_override("font_size", 26)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	_label.add_theme_constant_override("shadow_offset_x", 2)
	_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(_label)


func set_coins(amount: int) -> void:
	_label.text = str(amount)


func shake() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1.6, 0.5, 0.5), 0.08)
	tween.tween_property(self, "modulate", Color.WHITE, 0.18)
