extends AnimatableBody2D

var travel = 0.0
var speed = 0.0
var start_y = 0.0
var time = 0.0

func _ready() -> void:
	start_y = position.y
	time = randf_range(0, TAU)
	set_physics_process(travel > 0)

func _physics_process(delta: float) -> void:
	time += delta * speed
	position.y = start_y + sin(time) * travel
