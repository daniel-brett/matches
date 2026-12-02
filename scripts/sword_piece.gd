extends Node2D

signal sword_clicked(row_index: int)

var row_index: int = 0
var is_highlighted: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var collision: Area2D = $Area2D

func _ready() -> void:
	collision.input_event.connect(_on_input_event)

func set_highlight(active: bool) -> void:
	is_highlighted = active
	var tween := create_tween()
	var target_color := Color(1.0, 0.85, 0.1) if active else Color(1.0, 1.0, 1.0)
	tween.tween_property(sprite, "modulate", target_color, 0.2)

	# Slight float animation when highlighted
	var target_y := -8.0 if active else 0.0
	tween.parallel().tween_property(self, "position:y", position.y + target_y, 0.2)

func animate_remove() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.parallel().tween_property(self, "position:y", position.y + 30.0, 0.3)
	await tween.finished
	queue_free()

func _on_input_event(_viewport, event: InputEvent, _shape_idx) -> void:
	if event is InputEventScreenTouch and event.pressed:
		emit_signal("sword_clicked", row_index)
	# Mouse click for desktop testing
	if event is InputEventMouseButton and event.pressed:
		emit_signal("sword_clicked", row_index)
