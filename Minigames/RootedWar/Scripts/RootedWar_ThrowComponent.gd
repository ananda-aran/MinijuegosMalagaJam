extends Node

signal animation_end
@export var vueltas: float = 2.0
var start_position
var end_position = null
var start_rotation := 0.0

func _ready():
	$ThrowTimer.timeout.connect(on_timer_end)

func parabola(start, end, height, t) -> Vector2:
	var f = func(x): return -4 * height * x * x + 4 * height * x
	var mid = lerp(start, end, t)
	return Vector2(mid.x, f.call(t) + lerp(start.y, end.y, t))

func _process(delta) -> void:
	if !end_position: return
	var t: float = 1 - $ThrowTimer.time_left / $ThrowTimer.wait_time
	owner.global_position = parabola(start_position, end_position, -300, t)
	var way = 1.0 if start_position < end_position else -1.0
	owner.rotation = start_rotation + vueltas * TAU * t * way

func throw(target, travel_time):
	$ThrowTimer.start(travel_time)
	$AudioPlayer.play()
	start_position = owner.global_position
	end_position = target
	start_rotation = owner.rotation

func on_timer_end():
	owner.rotation = start_rotation + vueltas * TAU
	animation_end.emit()
