extends MinigameBase
class_name RootedWar_GameManager

@export var sprout:PackedScene
@export var players: Array[RootedWar_Player]

var sprout_scripts_by_player_number := {
	2: [
		{ "spawn": 1.0, "explode": 7.0},
	],
	3: [
		{ "spawn": 1.0, "explode": 7.0},
		{ "spawn": 4.0, "explode": 9.5},
	],
	4: [
		{ "spawn": 1.0, "explode": 7.0},
		{ "spawn": 4.0, "explode": 9.5},
		{ "spawn": 6.0, "explode": 12.0},
	]
}

var sprout_events
var time = null
var next_index := 0

func _ready() -> void:
	$UI.hide()
	sprout_events = sprout_scripts_by_player_number[PlayersController.GetPlayersCount()]
	for player_idx in range(len(players) - 1, -1, -1): # reverse loop
		if PlayersController.GetCurrentPlayersIds().has(player_idx):
			players[player_idx].player_id = player_idx
			players[player_idx].died.connect(_on_player_died)
		else:
			players[player_idx].queue_free()
			players.remove_at(player_idx)


func _on_player_died(player:RootedWar_Player):
	players.erase(player)
	if players.size() == 1:
		GameEnded(players[0].player_id)
	elif players.size() == 0:
		GameEnded(-1) # TODO: Sin ganadores


func _process(delta: float) -> void:
	if time == null: return
	time += delta

	while next_index < sprout_events.size() and sprout_events[next_index].spawn <= time:
		spawn_sprout(sprout_events[next_index].explode - sprout_events[next_index].spawn)
		next_index += 1


func OnMinigameStarted() -> void:
	time = 0.0
	$UI.show()
	$Music.play()
	for player in players:
		InputController.playerButtonPressed.connect(player.on_action_pressed)


func spawn_sprout(time_to_explode: float):
	var current_sprout:RootedWar_Sprout = sprout.instantiate()
	add_child(current_sprout)
	var selected_player = get_random_free_player()
	current_sprout.global_position = selected_player.get_spawner_position()
	selected_player.engaged_sprout = current_sprout
	selected_player.engagement = RootedWar_Player.Engagement.Engaged
	current_sprout.set_time(time_to_explode)
	current_sprout.current_player = selected_player


func get_random_free_player():
	return players.filter(func(n:RootedWar_Player): return n.engagement == RootedWar_Player.Engagement.Free).pick_random()


func GameEnded(winner:int)-> void:
	ScoreManager.AddVictoryToPlayer(winner)
	#Hace que no pueda recibir más input el minijuego
	StopMinigame()
	for player in players:
		if InputController.playerButtonPressed.is_connected(player.on_action_pressed):
			InputController.playerButtonPressed.disconnect(player.on_action_pressed)
	
	await get_tree().create_timer(1).timeout
	$UI.hide()
	TransitionToNextMinigame()
