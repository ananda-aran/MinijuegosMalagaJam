class_name RootedWar_Sprout
extends Node2D

signal target_reached
@export var resistance: int = 3
@export var max_travel_time: float = 1.0
@export var min_travel_time: float = 0.25
@export var time_to_top_travel_time: float = 12
@onready var current_resistance: int = resistance
@onready var game_manager: RootedWar_GameManager = get_tree().get_first_node_in_group('GameManager')
var current_player: RootedWar_Player = null

func _ready() -> void:
	$GrowTimer.timeout.connect(_on_timeout)
	animate_backpain()
	
func animate_backpain():	
	var tween = create_tween().set_loops()
	tween.tween_property($Brote, "scale", Vector2(3.9, 3.9), 0.1) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property($Brote, "scale", Vector2(3.0, 3.0), 0.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	

func _on_timeout() -> void:
	if current_player == null:
		await target_reached
	_explode()

func _explode() -> void:
	$Explosion.visible = true
	$Explosion.play()
	$Explosion/AudioPlayer.play()
	current_player.die()
	$Brote.visible = false

func pull() -> bool:
	if current_resistance > 0:
		current_resistance -= 1
		return false
	throw()
	return true

func set_time(time: float) -> void:
	$GrowTimer.start(time)

func throw() -> void:
	var travel_time := lerpf(max_travel_time, min_travel_time, clampf(game_manager.time / time_to_top_travel_time, 0, 1))
	var selected_player = game_manager.get_random_free_player()
	$ThrowComponent.throw(selected_player.get_spawner_position(), travel_time)
	selected_player.engaged_sprout = self
	selected_player.engagement = RootedWar_Player.Engagement.Incoming

	await $ThrowComponent.animation_end
	current_player = selected_player
	selected_player.engagement = RootedWar_Player.Engagement.Engaged
	current_resistance = resistance
	target_reached.emit()
	$DustEffect.emitting = true
