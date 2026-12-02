extends Node

# —— Signals ——
signal game_started
signal turn_changed(player: int)
signal row_selected(row_idx: int)
signal matches_removed(row_idx: int, remaining: int)
signal game_over(loser: int)
signal game_reset

# —— Constants ——
const INITIAL_ROWS := [3, 5, 7]
const PLAYER_NAMES := {
	1: "Captain",
	2: "Rival"
}

# —— State ——
var rows := [3, 5, 7]
var current_player := 1
var selected_row := -1
var selected_amount := 0
var game_active := false
var is_online := false

# ——————————————————————————————————————————
#  Game Flow
# ——————————————————————————————————————————

func start_game(online: bool = false) -> void:
	is_online = online
	rows = INITIAL_ROWS.duplicate()
	current_player = 1
	selected_row = -1
	selected_amount = 0
	game_active = true
	emit_signal("game_started")
	emit_signal("turn_changed", current_player)

func reset_game() -> void:
	game_active = false
	emit_signal("game_reset")
	start_game(is_online)

# ——————————————————————————————————————————
#  Player Actions
# ——————————————————————————————————————————

func select_row(row_idx: int) -> bool:
	if not _is_valid_turn():
		return false
	if rows[row_idx] == 0:
		return false

	selected_row = row_idx
	selected_amount = 0
	emit_signal("row_selected", row_idx)
	return true

func set_amount(amount: int) -> bool:
	if selected_row == -1:
		return false
	if amount < 1 or amount > rows[selected_row]:
		return false

	selected_amount = amount
	return true

func confirm_take() -> bool:
	if not _is_valid_turn():
		return false
	if selected_row == -1 or selected_amount == 0:
		return false

	return _process_take(selected_row, selected_amount)

# ——————————————————————————————————————————
#  Internal Logic
# ——————————————————————————————————————————

func _process_take(row_idx: int, amount: int) -> bool:
	rows[row_idx] -= amount
	emit_signal("matches_removed", row_idx, rows[row_idx])

	if _total_remaining() == 0:
		game_active = false
		emit_signal("game_over", current_player)  # Took last sword = walks the plank!
		return true

	selected_row = -1
	selected_amount = 0
	_next_turn()
	return true

func _next_turn() -> void:
	current_player = 2 if current_player == 1 else 1
	emit_signal("turn_changed", current_player)

func _total_remaining() -> int:
	return rows[0] + rows[1] + rows[2]

func _is_valid_turn() -> bool:
	# In online mode, only allow the local player to act
	if is_online and current_player != NetworkManager.local_player_id:
		return false
	return game_active

# ——————————————————————————————————————————
#  Helpers
# ——————————————————————————————————————————

func get_player_name(player: int) -> String:
	return PLAYER_NAMES.get(player, "Unknown")

func get_row_count(row_idx: int) -> int:
	return rows[row_idx]
