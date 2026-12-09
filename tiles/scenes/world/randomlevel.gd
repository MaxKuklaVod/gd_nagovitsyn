extends Node2D

enum RandomType {Random, Perlin, Kruskal}

@export var size: Vector2i = Vector2i(23, 17)
@export var random_type: RandomType = RandomType.Random
@export var destination = "maze"
@export var portal_text = "E · В лабиринт"

@onready var water: TileMapLayer = $water
@onready var ground: TileMapLayer = $ground
@onready var trees: TileMapLayer = $trees

var map: Array[Array]
var start_cell: Vector2i
var exit_cell: Vector2i

func _place_character(character: CharacterBody2D):
	character.global_position = ground.to_global(ground.map_to_local(start_cell))

func _ready() -> void:
	size = size.max(Vector2i(5, 5))
	if random_type == RandomType.Kruskal:
		map = MapGen._kruskal_map(size)
		start_cell = Vector2i.ONE
		exit_cell = size * 2 - Vector2i.ONE
	else:
		match random_type:
			RandomType.Random: map = MapGen._random_map(size)
			RandomType.Perlin: map = MapGen._perlin_map(size)
		var middle = floori(size.y / 2.0)
		start_cell = Vector2i(1, middle)
		exit_cell = Vector2i(size.x - 2, middle)
		for x in range(1, size.x - 1):
			map[middle][x] = 1

	_render()
	$Portal.position = ground.map_to_local(exit_cell)
	$Portal.destination = destination
	$Portal.get_node("Hint").text = portal_text

func _render():
	var ground_cells: Array[Vector2i] = []
	for y in map.size():
		for x in map[y].size():
			var cell = Vector2i(x, y)
			if map[y][x] == 0:
				water.set_cell(cell, 0, Vector2i.ZERO)
			else:
				ground_cells.append(cell)
				ground.set_cell(cell, 0, Vector2i(1, 1))

	if random_type != RandomType.Kruskal:
		ground.set_cells_terrain_connect(ground_cells, 0, 0, false)
		_place_trees()

func _place_trees():
	for y in range(2, size.y - 2, 2):
		if abs(y - start_cell.y) < 2:
			continue
		for x in range(2, size.x - 2, 2):
			if map[y][x] == 1 and map[y - 1][x] == 1 and randf() < 0.4:
				trees.set_cell(Vector2i(x, y - 1), 0, Vector2i.ZERO)
				trees.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
