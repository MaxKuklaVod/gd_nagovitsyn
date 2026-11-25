extends Node2D

@export var max_health = 3

var current_health = 3:
	set(value):
		current_health = clampi(value, 0, max_health)
		$Panel/Hearts.text = "♥".repeat(current_health) + "♡".repeat(max_health - current_health)

func _ready() -> void:
	current_health = max_health
