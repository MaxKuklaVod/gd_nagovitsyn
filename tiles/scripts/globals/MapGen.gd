extends Node

func _empty_map(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = []
	for y in size.y:
		var row: Array = []
		row.resize(size.x)
		row.fill(0)
		map.append(row)
	return map

func _random_map(size: Vector2i) -> Array[Array]:
	var map = _empty_map(size)
	for y in range(1, size.y - 1):
		for x in range(1, size.x - 1):
			if randf() < 0.8:
				map[y][x] = 1
	return map

func _perlin_map(size: Vector2i) -> Array[Array]:
	var noise = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.frequency = 0.12
	noise.seed = randi()
	var map = _empty_map(size)
	for y in range(1, size.y - 1):
		for x in range(1, size.x - 1):
			if noise.get_noise_2d(x, y) > -0.1:
				map[y][x] = 1
	return map

func _kruskal_map(size: Vector2i) -> Array[Array]:
	var map = _empty_map(size * 2 + Vector2i.ONE)
	var rooms: Array[Vector2i] = []
	var parents: Array[int] = []
	var edges: Array[Vector2i] = []

	for y in size.y:
		for x in size.x:
			var room = y * size.x + x
			var cell = Vector2i(x * 2 + 1, y * 2 + 1)
			rooms.append(cell)
			parents.append(room)
			map[cell.y][cell.x] = 1
			if x + 1 < size.x:
				edges.append(Vector2i(room, room + 1))
			if y + 1 < size.y:
				edges.append(Vector2i(room, room + size.x))

	# Порядок после перемешивания задаёт случайные веса рёбер.
	edges.shuffle()
	for edge in edges:
		var first = _find_room(parents, edge.x)
		var second = _find_room(parents, edge.y)
		if first == second:
			continue
		parents[second] = first
		var passage = (rooms[edge.x] + rooms[edge.y]) / 2
		map[passage.y][passage.x] = 1

	return map

func _find_room(parents: Array[int], room: int) -> int:
	while parents[room] != room:
		parents[room] = parents[parents[room]]
		room = parents[room]
	return room
