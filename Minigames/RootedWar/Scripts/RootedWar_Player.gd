class_name RootedWar_Player
extends Node2D

var engaged_sprout:RootedWar_Sprout = null
var player_id:int = 0
enum Status {Free, Pulling, Dead, Hurt}
enum Engagement {Free, Incoming, Engaged}
var status:Status = Status.Free
var engagement:Engagement = Engagement.Free
@export var expanding_area: RootedWar_AoE

signal died(player: RootedWar_Player)

func die() -> void:
	status = Status.Dead
	expanding_area.grow_grass($Spawner.global_position, 0.5)
	died.emit(self)

	await death_animation()
	queue_free()


func death_animation():
	
	var back := Vector2.LEFT * scale.x
	var duration := 1.0
	var distance := 1000.0
	var height := 400.0

	var start := global_position
	var tween := create_tween().set_parallel(true)

	tween.tween_property(self, "global_position:x", start.x + back.x * distance, duration)\
		.set_trans(Tween.TRANS_LINEAR)
	var y_tween := create_tween()
	y_tween.tween_property(self, "global_position:y", start.y - height, duration * 0.5)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	y_tween.tween_property(self, "global_position:y", start.y, duration * 0.5)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "rotation", rotation + TAU * 2.0 * -sign(back.x), duration)\
		.set_trans(Tween.TRANS_LINEAR)
	await tween.finished
	

func backpain_animation():
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($BackPain, "scale", Vector2.ONE * 2.0, 0.35)
	tween.tween_property($BackPain, "scale", Vector2.ONE, 0.35)	

func _ready() -> void:
	$AnimatedSprite2D.animation_finished.connect(on_end_animation)
	backpain_animation()
	

func on_action_pressed(player: int):
	if status == Status.Dead: return
	if status == Status.Hurt: return
	if player == player_id:
		try_pull()

func on_end_animation():
	if status == Status.Pulling:
		status = Status.Free # TODO: Fallo. Plantear bien los estados
		$AnimatedSprite2D.play("default")

func _process(delta: float) -> void:
	if(status != Status.Free): return
	$AnimatedSprite2D.animation = 'default'


func get_spawner_position() -> Vector2:
	return $Spawner.global_position

	
func try_pull():
	if engagement == Engagement.Free and $AnimatedSprite2D.animation != 'throw':
		status = Status.Hurt
		$AnimatedSprite2D.animation = 'pain'
		$BackPain.visible = true
		TweenAnimator.ShakeNode2D(self)
		await get_tree().create_timer(2).timeout
		$BackPain.visible = false
		status = Status.Free
		return
	if engaged_sprout and engagement == Engagement.Engaged:
		status = Status.Pulling
		if engaged_sprout.pull():
			$AnimatedSprite2D.animation = 'throw'
			engaged_sprout.current_player = null
			engaged_sprout = null
			engagement = Engagement.Free
		else:
			$AnimatedSprite2D.animation = 'pull'
