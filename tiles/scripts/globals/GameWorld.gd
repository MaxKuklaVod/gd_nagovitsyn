extends Node

@onready var levels = {
	"meadow": "res://scenes/world/meadow.tscn",
	"random": "res://scenes/world/randomlevel.tscn",
	"maze": "res://scenes/world/maze.tscn"
}

var world: Node2D = null
var player: CharacterBody2D = null
var current_level: Node2D

func _ready() -> void:
	get_viewport().size_changed.connect(_update_camera_limits)

func _set_world(node: Node2D):
	world = node
	
func _set_player(character: CharacterBody2D):
	player = character
	
func _load_level(name: String):
	if current_level:
		world.remove_child(current_level)
		current_level.queue_free()
	var node: Node2D = load(levels[name]).instantiate()
	current_level = node
	world.add_child(node)
	world.move_child(node, 0)
	node._place_character(player)
	player.velocity = Vector2.ZERO
	player.reset_physics_interpolation()
	_update_camera_limits()

func _update_camera_limits():
	if not is_instance_valid(current_level) or not is_instance_valid(player):
		return
	var camera: Camera2D = player.get_node("Camera2D")
	var water: TileMapLayer = current_level.get_node("water")
	var bounds = water.get_used_rect()
	var half_tile = Vector2(water.tile_set.tile_size) * 0.5
	var top_left = water.to_global(water.map_to_local(bounds.position) - half_tile)
	var bottom_right = water.to_global(water.map_to_local(bounds.end) - half_tile)
	var view_size = camera.get_viewport_rect().size / camera.zoom
	var padding = (view_size - (bottom_right - top_left)).max(Vector2.ZERO) * 0.5
	camera.limit_left = floori(top_left.x - padding.x)
	camera.limit_top = floori(top_left.y - padding.y)
	camera.limit_right = ceili(bottom_right.x + padding.x)
	camera.limit_bottom = ceili(bottom_right.y + padding.y)
	camera.reset_smoothing()
	camera.force_update_scroll()
