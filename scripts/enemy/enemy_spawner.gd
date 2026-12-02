extends Node2D

## Genera enemigos poco a poco alrededor de su posición.
## El máximo de enemigos vivos se controla desde Game (game.gd).

@export var enemy_scene: PackedScene
@export var spawn_interval: float = 4.0
@export var interval_variation: float = 1.5
@export var initial_delay: float = 2.0
@export var spawn_radius: float = 110.0
@export var enabled: bool = true

var _timer: Timer
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("enemy_spawners")
	_rng.randomize()

	_timer = Timer.new()
	_timer.one_shot = true
	_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	add_child(_timer)
	_timer.timeout.connect(_on_timer_timeout)

	_schedule_next(initial_delay + _rng.randf_range(0.0, 1.5))

func _schedule_next(delay: float) -> void:
	_timer.start(max(delay, 0.1))

func _on_timer_timeout() -> void:
	_try_spawn()
	var variation := _rng.randf_range(-interval_variation, interval_variation)
	_schedule_next(spawn_interval + variation)

func _try_spawn() -> void:
	if not enabled or enemy_scene == null:
		return

	var game = get_tree().get_first_node_in_group("game")
	if game and game.has_method("can_spawn_enemy") and not game.can_spawn_enemy():
		return

	var enemy := enemy_scene.instantiate() as Node2D
	if enemy == null:
		return

	var spawn_position := _find_spawn_position()

	var parent := get_parent()
	parent.add_child(enemy)

	# Posición aleatoria alrededor del spawner, evitando muros/obstáculos
	enemy.global_position = spawn_position

	# Pequeña aparición con fade-in
	enemy.modulate.a = 0.0
	var tween := enemy.create_tween()
	tween.tween_property(enemy, "modulate:a", 1.0, 0.35)

func _find_spawn_position() -> Vector2:
	var space := get_world_2d().direct_space_state
	var params := PhysicsPointQueryParameters2D.new()
	params.collision_mask = 1
	params.collide_with_areas = false
	params.collide_with_bodies = true

	var candidate := global_position
	for _i in 10:
		var angle := _rng.randf() * TAU
		var distance := sqrt(_rng.randf()) * spawn_radius
		candidate = global_position + Vector2(cos(angle), sin(angle)) * distance
		params.position = candidate
		if space.intersect_point(params, 1).is_empty():
			return candidate

	return candidate
