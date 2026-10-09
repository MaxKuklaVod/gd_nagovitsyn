extends Node2D

@onready var player = get_node("Player")
@onready var asteroid = get_node("Asteroid")
@onready var orbiter = $Orbiter
@onready var enemies = $enemies
@onready var life_label: Label = $HUD/lifeLabel
@onready var enemy_scene = preload("res://scenes/enemy.tscn")

var count := 10

var life_time: float = 0.0   # сколько корабль прожил без столкновений, секунды
var best_time: float = 0.0   # лучший результат за сессию

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Любое столкновение корабля сбрасывает счётчик (щит корабль отключает сам).
	player.hit.connect(_on_player_hit)
	orbiter.target = player

	for i in count:
		var enemy_instance = enemy_scene.instantiate()
		enemy_instance.scale = Vector2(0.7,0.7)
		enemies.add_child(enemy_instance)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for child in enemies.get_children():
		child.separate(enemies)
		child.cohesion(enemies)
		child.align(enemies)

	life_time += delta
	best_time = max(best_time, life_time)
	life_label.text = "Время жизни: %.1f с\nРекорд: %.1f с" % [life_time, best_time]


func _on_player_hit() -> void:
	life_time = 0.0
