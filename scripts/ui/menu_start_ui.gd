class_name MenuStartUI
extends Control

signal play_pressed
signal credits_pressed
signal cards_pressed


@export var pulse_settings: CardPulseSettings
@export var play_button: Button
@export var coin_counter: CoinCounter
@export var cards_button: Button


func _ready() -> void:
	play_button.resized.connect(_update_play_button_shader_size)
	_update_play_button_shader_size()
	cards_button.resized.connect(_update_cards_pivot)
	_update_cards_pivot()
	_start_cards_pulse()


func _start_cards_pulse() -> void:
	var pulse := create_tween().set_loops()
	pulse.tween_interval(pulse_settings.card_pulse_interval)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2(pulse_settings.card_pulse_peak_scale, pulse_settings.card_pulse_peak_scale),
		pulse_settings.card_pulse_peak_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(
		cards_button, "rotation_degrees", pulse_settings.card_pulse_peak_rotation, pulse_settings.card_pulse_peak_duration
	)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2.ONE,
		pulse_settings.card_pulse_settle_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(
		cards_button, "rotation_degrees", pulse_settings.card_pulse_settle_rotation, pulse_settings.card_pulse_settle_duration
	)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2(pulse_settings.card_pulse_second_scale, pulse_settings.card_pulse_second_scale),
		pulse_settings.card_pulse_second_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(
		cards_button, "rotation_degrees", pulse_settings.card_pulse_second_rotation, pulse_settings.card_pulse_second_duration
	)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2.ONE,
		pulse_settings.card_pulse_end_duration,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(cards_button, "rotation_degrees", 0.0, pulse_settings.card_pulse_end_duration)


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
