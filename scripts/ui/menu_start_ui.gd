class_name MenuStartUI
extends Control

signal play_pressed
signal credits_pressed

@export var play_button: Button
@export var coin_counter: CoinCounter


func _ready() -> void:
	play_button.resized.connect(_update_play_button_shader_size)
	_update_play_button_shader_size()


func _update_play_button_shader_size() -> void:
	(play_button.material as ShaderMaterial).set_shader_parameter("button_size", play_button.size)


func set_coins(amount: int) -> void:
	coin_counter.set_coins(amount)


func _on_play_button_pressed() -> void:
	play_pressed.emit()


func _on_credits_button_pressed() -> void:
	credits_pressed.emit()


func _on_feedback_button_pressed() -> void:
	OS.shell_open("https://tally.so/r/xVJbqr")
