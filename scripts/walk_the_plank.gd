extends Node2D

# —— Node refs ——
@onready var pirate_sprite: Sprite2D = $PirateSprite if has_node("PirateSprite") else null
@onready var plank_sprite: Sprite2D = $PlankSprite if has_node("PlankSprite") else null
@onready var splash_particles: GPUParticles2D = $SplashParticles if has_node("SplashParticles") else null
@onready var result_label: Label = $ResultLabel if has_node("ResultLabel") else null
@onready var play_again_btn: Button = $PlayAgainButton if has_node("PlayAgainButton") else null
@onready var main_menu_btn: Button = $MainMenuButton if has_node("MainMenuButton") else null
@onready var anim_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null

# ——————————————————————————————————————————
#  Setup
# ——————————————————————————————————————————

func _ready() -> void:
	if play_again_btn:
		play_again_btn.pressed.connect(_on_play_again)
		play_again_btn.visible = false
	if main_menu_btn:
		main_menu_btn.pressed.connect(_on_main_menu)
		main_menu_btn.visible = false

func play_lose_sequence(loser_name: String) -> void:
	result_label.text = "💀 %s walks the plank!" % loser_name
	anim_player.play("walk_plank")
	await anim_player.animation_finished
	_show_splash()
	await get_tree().create_timer(1.0).timeout
	_show_buttons()

# ——————————————————————————————————————————
#  Animations
# ——————————————————————————————————————————

func _show_splash() -> void:
	splash_particles.emitting = true
	var tween := create_tween()
	# Shake the camera / screen
	tween.tween_property(self, "position", Vector2(10, 0), 0.05)
	tween.tween_property(self, "position", Vector2(-10, 0), 0.05)
	tween.tween_property(self, "position", Vector2(5, 0), 0.05)
	tween.tween_property(self, "position", Vector2(0, 0), 0.05)

func _show_buttons() -> void:
	play_again_btn.visible = true
	main_menu_btn.visible = true
	var tween := create_tween()
	tween.tween_property(play_again_btn, "modulate:a", 1.0, 0.4)
	tween.parallel().tween_property(main_menu_btn, "modulate:a", 1.0, 0.4)

# ——————————————————————————————————————————
#  Button Handlers
# ——————————————————————————————————————————

func _on_play_again() -> void:
	GameManager.reset_game()
	get_tree().change_scene_to_file("res://scenes/GameBoard.tscn")

func _on_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
