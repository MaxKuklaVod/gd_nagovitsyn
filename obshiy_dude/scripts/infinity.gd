extends Node2D

@export var platform_scene: PackedScene

@onready var platforms = $platforms
@onready var spawn = $Spawn
@onready var finish = $Finish
@onready var restart_timer = $RestartTimer

var camera: Camera2D
var player: CharacterBody2D
var hud: Node2D
var completed_distance = 0.0

func start(character: CharacterBody2D, level_camera: Camera2D, level_hud: Node2D):
	player = character
	camera = level_camera
	hud = level_hud
	hud.current_health = hud.max_health
	create_section()
	respawn_player()

func _physics_process(_delta: float) -> void:
	if not player or player.position.y < 700 or not restart_timer.is_stopped():
		return

	hud.current_health -= 1
	if hud.current_health == 0:
		restart_timer.start()
	else:
		respawn_player()

func create_section():
	for platform in platforms.get_children():
		platforms.remove_child(platform)
		platform.queue_free()

	var platform_position = spawn.position + Vector2(0, 45)
	create_platform(platform_position, 0, 0)

	while platform_position.x - spawn.position.x < 1200:
		var distance = completed_distance + platform_position.x - spawn.position.x
		var difficulty = clampf(distance / 5000.0, 0, 1)
		platform_position.x += randf_range(85, 110) + difficulty * 60
		platform_position.y = clampf(platform_position.y + randf_range(-28, 28), 380, 510)
		create_platform(platform_position, 10 + difficulty * 22, 1.5 + difficulty * 1.7)

	platform_position.x += 90
	create_platform(platform_position, 0, 0)
	finish.position = platform_position + Vector2(0, -36)

func create_platform(platform_position: Vector2, travel: float, speed: float):
	var platform = platform_scene.instantiate()
	platform.position = platform_position
	platform.travel = travel
	platform.speed = speed
	platforms.add_child(platform)

func respawn_player():
	player.respawn(spawn.global_position)
	camera.reset_smoothing()
	camera.force_update_scroll()

func _on_finish_body_entered(body: Node2D):
	if body == player:
		finish_section.call_deferred()

func finish_section():
	completed_distance += finish.position.x - spawn.position.x
	create_section()
	respawn_player()

func _on_restart_timer_timeout():
	completed_distance = 0.0
	hud.current_health = hud.max_health
	create_section()
	respawn_player()
