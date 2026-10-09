extends Node2D

# Враг, который кружит вокруг цели (игрока) на заданном радиусе.

@export var radius: float = 150.0          # радиус орбиты, пиксели
@export var angular_speed: float = 2.0     # скорость вращения, радианы в секунду (минус — в другую сторону)
@export var follow_sharpness: float = 8.0  # насколько плотно держится орбиты (больше = жёстче)
@export var look_at_player: bool = false   # false — носом по ходу полёта, true — смотрит на игрока

var target: Node2D = null
var angle: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	angle = randf() * TAU


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if target == null:
		return

	angle = wrapf(angle + angular_speed * delta, 0.0, TAU)
	var desired: Vector2 = target.global_position + Vector2.RIGHT.rotated(angle) * radius
	var old_position: Vector2 = global_position
	var teleported := false

	# Если игрок перескочил через край экрана, сразу переносимся вместе с ним,
	# иначе плавно подтягиваемся к точке на орбите.
	if global_position.distance_to(desired) > radius * 3:
		global_position = desired
		teleported = true
	else:
		global_position = global_position.lerp(desired, 1.0 - exp(-follow_sharpness * delta))

	# Куда смотрит нос.
	var look_dir: Vector2
	if look_at_player:
		look_dir = global_position.direction_to(target.global_position)
	else:
		# По направлению реального движения за этот кадр
		# (учитывает и вращение по кругу, и то, как он догоняет игрока).
		var moved: Vector2 = global_position - old_position
		if teleported or moved.length() < 0.01:
			# После переноса через край или если почти стоим — берём касательную к орбите.
			look_dir = Vector2.RIGHT.rotated(angle + signf(angular_speed) * PI / 2)
		else:
			look_dir = moved

	# Спрайт нарисован носом вниз, а angle() считает от оси X, поэтому - PI/2.
	rotation = look_dir.angle() - PI / 2
