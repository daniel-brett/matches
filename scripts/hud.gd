extends CanvasLayer

# —— Node refs ——
@onready var turn_label: Label = $TurnLabel
@onready var player1_panel: Panel = $Player1Panel
@onready var player2_panel: Panel = $Player2Panel
@onready var confirm_btn: Button = $ConfirmButton
@onready var amount_slider: HSlider = $AmountSlider
@onready var amount_label: Label = $AmountLabel
@onready var status_label: Label = $StatusLabel

const ACTIVE_COLOR := Color(0.9, 0.7, 0.1)    # Gold - active player
const INACTIVE_COLOR := Color(0.3, 0.3, 0.3)   # Grey - waiting player

func _ready() -> void:
	GameManager.turn_changed.connect(_on_turn_changed)
	GameManager.row_selected.connect(_on_row_selected)
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over.connect(_on_game_over)
	confirm_btn.pressed.connect(_on_confirm_pressed)
	amount_slider.value_changed.connect(_on_slider_changed)
	confirm_btn.disabled = true
	amount_slider.visible = false

func _on_game_started() -> void:
	turn_label.text = "☠️ %s's Turn" % GameManager.get_player_name(1)
	status_label.text = "Select a row, Captain!"
	confirm_btn.disabled = true
	amount_slider.visible = false
	_update_player_panels(1)

func _on_turn_changed(player: int) -> void:
	turn_label.text = "☠️ %s's Turn" % GameManager.get_player_name(player)
	status_label.text = "Select a row!"
	confirm_btn.disabled = true
	amount_slider.visible = false
	_update_player_panels(player)

func _on_row_selected(row_idx: int) -> void:
	var max_swords := GameManager.get_row_count(row_idx)
	amount_slider.min_value = 1
	amount_slider.max_value = max_swords
	amount_slider.value = 1
	amount_slider.visible = true
	amount_label.text = "Take: 1 sword"
	confirm_btn.disabled = false
	status_label.text = "How many swords to take?"

func _on_slider_changed(value: float) -> void:
	var amount := int(value)
	GameManager.set_amount(amount)
	amount_label.text = "Take: %d sword%s" % [amount, "s" if amount > 1 else ""]

func _on_confirm_pressed() -> void:
	GameManager.confirm_take()
	confirm_btn.disabled = true
	amount_slider.visible = false

func _on_game_over(loser: int) -> void:
	var loser_name := GameManager.get_player_name(loser)
	status_label.text = "💀 %s walks the plank!" % loser_name
	confirm_btn.visible = false
	amount_slider.visible = false

func _update_player_panels(active_player: int) -> void:
	var tween := create_tween()
	var p1_color := ACTIVE_COLOR if active_player == 1 else INACTIVE_COLOR
	var p2_color := ACTIVE_COLOR if active_player == 2 else INACTIVE_COLOR
	tween.tween_property(player1_panel, "modulate", p1_color, 0.3)
	tween.parallel().tween_property(player2_panel, "modulate", p2_color, 0.3)
