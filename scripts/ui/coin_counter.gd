class_name CoinCounter
extends HBoxContainer

@export var error_flash_duration := 0.08
@export var error_recover_duration := 0.18
@export var rewards_theme: Theme
@export var icon_size: int = 22
@export var label_font_size: int = 18

var _icon: TextureRect
var _label: Label


func _init() -> void:
	alignment = ALIGNMENT_CENTER
	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_label = Label.new()
	_label.text = "0"
	_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(_label)


func _ready() -> void:
	add_theme_constant_override(
		"separation", rewards_theme.get_constant("separation", "CoinCounter")
	)
	_icon.texture = rewards_theme.get_icon("coin_token", "CardsUI")
	_icon.custom_minimum_size = Vector2(icon_size, icon_size)
	_label.add_theme_color_override(
		"font_shadow_color", rewards_theme.get_color("label_shadow", "CoinCounter")
	)
	_label.add_theme_constant_override(
		"shadow_offset_x", rewards_theme.get_constant("shadow_offset", "CoinCounter")
	)
	_label.add_theme_constant_override(
		"shadow_offset_y", rewards_theme.get_constant("shadow_offset", "CoinCounter")
	)
	_label.add_theme_font_size_override("font_size", label_font_size)


func set_coins(amount: int) -> void:
	_label.text = str(amount)


func shake() -> void:
	var tween := create_tween()
	tween.tween_property(
		self,
		"modulate",
		rewards_theme.get_color("error_modulate", "CoinCounter"),
		error_flash_duration,
	)
	tween.tween_property(self, "modulate", Color.WHITE, error_recover_duration)
