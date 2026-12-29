class_name CoinCounter
extends HBoxContainer

const COUNTER_SEPARATION := 4
const LABEL_SHADOW_COLOR := Color(0, 0, 0, 0.35)
const LABEL_SHADOW_OFFSET := 2
const ERROR_MODULATE_COLOR := Color(1.6, 0.5, 0.5)
const ERROR_FLASH_DURATION := 0.08
const ERROR_RECOVER_DURATION := 0.18

@export var icon_size: int = 22
@export var label_font_size: int = 18

var _icon: CoinIcon
var _label: Label


func _init() -> void:
	alignment = ALIGNMENT_CENTER
	add_theme_constant_override("separation", COUNTER_SEPARATION)
	_icon = CoinIcon.new()
	add_child(_icon)
	_label = Label.new()
	_label.text = "0"
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_shadow_color", LABEL_SHADOW_COLOR)
	_label.add_theme_constant_override("shadow_offset_x", LABEL_SHADOW_OFFSET)
	_label.add_theme_constant_override("shadow_offset_y", LABEL_SHADOW_OFFSET)
	add_child(_label)


func _ready() -> void:
	_icon.custom_minimum_size = Vector2(icon_size, icon_size)
	_label.add_theme_font_size_override("font_size", label_font_size)


func set_coins(amount: int) -> void:
	_label.text = str(amount)


func shake() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", ERROR_MODULATE_COLOR, ERROR_FLASH_DURATION)
	tween.tween_property(self, "modulate", Color.WHITE, ERROR_RECOVER_DURATION)
