extends Node

signal player_died(player: Node)
signal match_ended(winner_text: String)

var alive_players: Array = []
var match_running := false


func _ready() -> void:
	player_died.connect(_on_player_died)


func register_player(player: Node) -> void:
	if player not in alive_players:
		alive_players.append(player)


func start_match() -> void:
	match_running = true
	alive_players.clear()
	for player in get_tree().get_nodes_in_group("players"):
		register_player(player)


func _on_player_died(player: Node) -> void:
	if player in alive_players:
		alive_players.erase(player)
	if match_running and alive_players.size() <= 1:
		match_running = false
		var winner := "Draw"
		if alive_players.size() == 1:
			winner = "You Win!"
		elif alive_players.is_empty():
			winner = "Defeat"
		match_ended.emit(winner)
