extends Node

# This will be fully built out in Phase 2 with Nakama
# For now it holds the local player reference

var local_player_id := 1  # Default to player 1 for local play
var opponent_name := "Rival"
var connected_to_server := false

# TODO Phase 2:
# - Nakama client setup
# - Matchmaking
# - Private lobby codes
# - Real-time game state sync
# - Friend system
# - Reconnection handling

func _ready() -> void:
	print("NetworkManager ready - Online features coming in Phase 2!")
