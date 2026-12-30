class_name CoinCounter
extends HBoxContainer

const ERROR_FLASH_DURATION := 0.08
const ERROR_RECOVER_DURATION := 0.18

@export var rewards_theme: Theme
@export var icon_size: int = 22
@export var label_font_size: int = 18

var _icon: CoinIcon
var _label: Label


func _init() -> void:
	alignment = ALIGNMENT_CENTER
	_icon = CoinIcon.new()
	add_child(_icon)
	_label = Label.new()
	_label.text = "0"
	_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(_label)


func _ready() -> void:
	add_theme_constant_override(
		"separation", rewards_theme.get_constant("separation", "CoinCounter")
	)
	_icon.theme = rewards_theme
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
		ERROR_FLASH_DURATION,
	)
	tween.tween_property(self, "modulate", Color.WHITE, ERROR_RECOVER_DURATION)
