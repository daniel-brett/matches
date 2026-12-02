extends Node2D

# —— Signals ——
signal row_clicked(row_idx: int)

# —— Config ——
const SWORD_SCENE = preload("res://scenes/pieces/Sword.tscn")
const ROW_Y_POSITIONS := [250.0, 450.0, 650.0]
const SWORD_SPACING := 70.0
const HIGHLIGHT_COLOR := Color(1.0, 0.85, 0.1, 1.0)  # Gold
const NORMAL_COLOR := Color(1.0, 1.0, 1.0, 1.0)

# —— State ——
var sword_nodes: Array = [[], [], []]
var highlighted_row := -1

# ——————————————————————————————————————————
#  Setup
# ——————————————————————————————————————————

func _ready() -> void:
	print("BOARD READY")

	GameManager.matches_removed.connect(_on_matches_removed)
	GameManager.row_selected.connect(_on_row_selected)
	GameManager.game_reset.connect(_on_game_reset)

	setup_board()

func setup_board() -> void:
	_clear_board()
	for i in range(3):
		_build_row(i, GameManager.rows[i])

func _build_row(row_idx: int, count: int) -> void:
	var total_width := (count - 1) * SWORD_SPACING
	var start_x := -total_width / 2.0

	for i in range(count):
		var sword = SWORD_SCENE.instantiate()
		sword.position = Vector2(start_x + i * SWORD_SPACING, ROW_Y_POSITIONS[row_idx])
		sword.row_index = row_idx
		sword.sword_clicked.connect(_on_sword_clicked)
		add_child(sword)
		sword_nodes[row_idx].append(sword)

# ——————————————————————————————————————————
#  Visuals
# ——————————————————————————————————————————

func highlight_row(row_idx: int) -> void:
	_clear_highlights()
	highlighted_row = row_idx
	for sword in sword_nodes[row_idx]:
		sword.set_highlight(true)

func _clear_highlights() -> void:
	for row in sword_nodes:
		for sword in row:
			sword.set_highlight(false)
	highlighted_row = -1

func _clear_board() -> void:
	for row in sword_nodes:
		for sword in row:
			sword.queue_free()
	sword_nodes = [[], [], []]

# ——————————————————————————————————————————
#  Event Handlers
# ——————————————————————————————————————————

func _on_sword_clicked(row_idx: int) -> void:
	print("Sword clicked row: ", row_idx)
	GameManager.select_row(row_idx)
	emit_signal("row_clicked", row_idx)

func _on_row_selected(row_idx: int) -> void:
	highlight_row(row_idx)

func _on_matches_removed(row_idx: int, remaining: int) -> void:
	var current_count: int = sword_nodes[row_idx].size()
	var to_remove := current_count - remaining

	for i in range(to_remove):
		if sword_nodes[row_idx].size() > 0:
			var sword = sword_nodes[row_idx].pop_back()
			sword.animate_remove()

	_clear_highlights()

func _on_game_reset() -> void:
	setup_board()
	
