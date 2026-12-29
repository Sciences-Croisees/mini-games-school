class_name MenuStartUI
extends Control

signal play_pressed
signal credits_pressed
signal cards_pressed

const CARD_FLOAT_OFFSET := 5.0
const CARD_FLOAT_DURATION := 1.15
const CARD_PULSE_INTERVAL := 2.4
const CARD_PULSE_PEAK_SCALE := 1.07
const CARD_PULSE_PEAK_ROTATION := -2.0
const CARD_PULSE_PEAK_DURATION := 0.12
const CARD_PULSE_SETTLE_ROTATION := 1.5
const CARD_PULSE_SETTLE_DURATION := 0.18
const CARD_PULSE_SECOND_SCALE := 1.04
const CARD_PULSE_SECOND_ROTATION := -1.0
const CARD_PULSE_SECOND_DURATION := 0.10
const CARD_PULSE_END_DURATION := 0.24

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
		base_y - CARD_FLOAT_OFFSET,
		CARD_FLOAT_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.parallel().tween_property(
		cards_button,
		"offset_bottom",
		base_bottom - CARD_FLOAT_OFFSET,
		CARD_FLOAT_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(
		cards_button,
		"offset_top",
		base_y + CARD_FLOAT_OFFSET,
		CARD_FLOAT_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.parallel().tween_property(
		cards_button,
		"offset_bottom",
		base_bottom + CARD_FLOAT_OFFSET,
		CARD_FLOAT_DURATION,
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _start_cards_pulse() -> void:
	var pulse := create_tween().set_loops()
	pulse.tween_interval(CARD_PULSE_INTERVAL)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2(CARD_PULSE_PEAK_SCALE, CARD_PULSE_PEAK_SCALE),
		CARD_PULSE_PEAK_DURATION,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(
		cards_button, "rotation_degrees", CARD_PULSE_PEAK_ROTATION, CARD_PULSE_PEAK_DURATION
	)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2.ONE,
		CARD_PULSE_SETTLE_DURATION,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(
		cards_button, "rotation_degrees", CARD_PULSE_SETTLE_ROTATION, CARD_PULSE_SETTLE_DURATION
	)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2(CARD_PULSE_SECOND_SCALE, CARD_PULSE_SECOND_SCALE),
		CARD_PULSE_SECOND_DURATION,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(
		cards_button, "rotation_degrees", CARD_PULSE_SECOND_ROTATION, CARD_PULSE_SECOND_DURATION
	)
	pulse.tween_property(
		cards_button,
		"scale",
		Vector2.ONE,
		CARD_PULSE_END_DURATION,
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse.parallel().tween_property(cards_button, "rotation_degrees", 0.0, CARD_PULSE_END_DURATION)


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
