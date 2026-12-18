class_name MenuLevelsUI
extends Control

signal back_pressed

@export var title_label: Label
@export var completed_banner: Label
@export var scrol_container: ScrollContainer
@export var grid_container: GridContainer


func set_completed_banner_visible(is_visible: bool) -> void:
	completed_banner.visible = is_visible


func _on_back_button_pressed() -> void:
	back_pressed.emit()
