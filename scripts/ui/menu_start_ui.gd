class_name MenuStartUI
extends Control

signal play_pressed
signal credits_pressed
signal cards_pressed

@export var play_button: Button
@export var coin_counter: CoinCounter
@export var cards_button: Button


func _ready() -> void:
	play_button.resized.connect(_update_play_button_shader_size)
	_update_play_button_shader_size()
	cards_button.resized.connect(_update_cards_pivot)
	_update_cards_pivot()
	_start_cards_float()
	_start_cards_pulse()


func _start_cards_float() -> void:
	var base_y := cards_button.offset_top
	var base_bottom := cards_button.offset_bottom
	var bob := create_tween().set_loops()
	bob.tween_property(
		cards_button,
		"offset_top",
		base_y - 5.0,
		1.15,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.parallel().tween_property(
		cards_button,
		"offset_bottom",
		base_bottom - 5.0,
		1.15,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(
		cards_button,
		"offset_top",
		base_y + 5.0,
		1.15,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.parallel().tween_property(
		cards_button,
		"offset_bottom",
		base_bottom + 5.0,
		1.15,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _start_cards_pulse() -> void:
	var pulse := create_tween().set_loops()
	pulse.tween_interval(2.4)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2(1.07, 1.07),
		0.12,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(cards_button, "rotation_degrees", -2.0, 0.12)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2.ONE,
		0.18,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(cards_button, "rotation_degrees", 1.5, 0.18)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2(1.04, 1.04),
		0.10,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(cards_button, "rotation_degrees", -1.0, 0.10)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2.ONE,
		0.24,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(cards_button, "rotation_degrees", 0.0, 0.24)


func _update_cards_pivot() -> void:
	cards_button.pivot_offset = cards_button.size / 2.0


func _update_play_button_shader_size() -> void:
	(play_button.material as ShaderMaterial).set_shader_parameter("button_size", play_button.size)


func set_coins(amount: int) -> void:
	coin_counter.set_coins(amount)


func _on_play_button_pressed() -> void:
	play_pressed.emit()


func _on_cards_button_pressed() -> void:
	cards_pressed.emit()


func _on_credits_button_pressed() -> void:
	credits_pressed.emit()


func _on_feedback_button_pressed() -> void:
	OS.shell_open("https://tally.so/r/xVJbqr")
