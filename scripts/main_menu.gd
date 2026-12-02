extends Control

@onready var play_local_btn: Button = $VBoxContainer/PlayLocalButton
@onready var play_online_btn: Button = $VBoxContainer/PlayOnlineButton
@onready var settings_btn: Button = $VBoxContainer/SettingsButton
@onready var title_label: Label = $TitleLabel
@onready var subtitle_label: Label = $SubtitleLabel

func _ready() -> void:
	play_local_btn.pressed.connect(_on_play_local)
	play_online_btn.pressed.connect(_on_play_online)
	settings_btn.pressed.connect(_on_settings)
	play_online_btn.disabled = true  # Phase 2 - Nakama online not yet implemented
	_animate_title()

func _animate_title() -> void:
	# Gentle rocking animation for the title (like a ship!)
	var tween := create_tween().set_loops()
	tween.tween_property(title_label, "rotation_degrees", 2.0, 1.5)\
		.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(title_label, "rotation_degrees", -2.0, 1.5)\
		.set_ease(Tween.EASE_IN_OUT)

func _on_play_local() -> void:
	GameManager.start_game(false)
	get_tree().change_scene_to_file("res://scenes/GameBoard.tscn")

func _on_play_online() -> void:
	# Online play arrives in Phase 2 (Nakama integration)
	# Button is disabled in scene but this guards against any accidental call
	_show_coming_soon()

func _show_coming_soon() -> void:
	var original_text := subtitle_label.text
	subtitle_label.text = "Online play coming in Phase 2! ☠️"
	var tween := create_tween()
	tween.tween_interval(2.5)
	tween.tween_callback(func(): subtitle_label.text = original_text)

func _on_settings() -> void:
	pass # TODO: Phase 3
