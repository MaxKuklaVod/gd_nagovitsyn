extends Area2D

@export var destination = ""

var player_nearby = false

func _unhandled_input(event: InputEvent) -> void:
	if not player_nearby or destination.is_empty() or $Door.is_playing():
		return
	if event.is_action_pressed("action"):
		$Hint.hide()
		get_viewport().set_input_as_handled()
		$Door.play("open")

func _on_body_entered(body: Node2D) -> void:
	if body == GameWorld.player:
		player_nearby = true
		$Hint.show()

func _on_body_exited(body: Node2D) -> void:
	if body == GameWorld.player:
		player_nearby = false
		$Hint.hide()

func _on_door_animation_finished() -> void:
	GameWorld._load_level.call_deferred(destination)
