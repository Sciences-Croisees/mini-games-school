class_name ButtonLevelUI
extends Button

signal selected(level_index: int)

const BADGE_OFFSET_LEFT := -42.0
const BADGE_OFFSET_TOP := -42.0
const BADGE_OFFSET_RIGHT := -6.0
const BADGE_OFFSET_BOTTOM := -6.0

var level_index: int
var _completed_badge: CheckBadge


func initialize(level_index_value: int, is_unlocked: bool) -> void:
	level_index = level_index_value
	text = str(level_index + 1)
	disabled = not is_unlocked
	pressed.connect(_on_pressed)
	ButtonPressAnimation.attach(self)
	_completed_badge = CheckBadge.new()
	_completed_badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_completed_badge.offset_left = BADGE_OFFSET_LEFT
	_completed_badge.offset_top = BADGE_OFFSET_TOP
	_completed_badge.offset_right = BADGE_OFFSET_RIGHT
	_completed_badge.offset_bottom = BADGE_OFFSET_BOTTOM
	_completed_badge.visible = false
	add_child(_completed_badge)


func set_completed_visible(is_completed: bool) -> void:
	_completed_badge.visible = is_completed


func set_unlocked(is_unlocked: bool) -> void:
	disabled = not is_unlocked


func set_current(is_current: bool) -> void:
	modulate = Color(1.264, 1.342, 1.264) if is_current else Color.WHITE


func _on_pressed() -> void:
	selected.emit(level_index)
