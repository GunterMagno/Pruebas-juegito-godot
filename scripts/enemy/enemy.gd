extends CharacterBody2D

@export var speed: float = 70.0
@export var detection_radius: float = 200.0
@export var lose_radius: float = 280.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

enum EnemyState { IDLE, CHASE }
var current_state: EnemyState = EnemyState.IDLE

var player: Node2D = null
var last_dir: Vector2 = Vector2.DOWN

func _ready() -> void:
	# Busca al player: primero por grupo, si no por ruta relativa en la escena
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	else:
		# Fallback: el player es hermano del enemigo en la escena Game
		player = get_parent().get_node_or_null("Player")
	
	if player == null:
		print("Enemy: no se encontró al Player. Comprueba que está en el grupo 'player' o se llama 'Player'.")
	
	sprite.play("idle_south")

func _physics_process(_delta: float) -> void:
	match current_state:
		EnemyState.IDLE:
			_state_idle()
		EnemyState.CHASE:
			_state_chase()    


func _state_idle() -> void:
	velocity = Vector2.ZERO
	if _dist_to_player() <= detection_radius:
		current_state = EnemyState.CHASE

func _state_chase() -> void:
	
	if player == null or _dist_to_player() > lose_radius:
		# Pierde al player → vuelve a idle
		velocity = Vector2.ZERO
		_play_idle()
		current_state = EnemyState.IDLE
		return

	var dir: Vector2 = (player.global_position - global_position).normalized()
	last_dir = dir
	velocity = dir * speed
	move_and_slide()
	_play_run(dir)

func _play_run(dir: Vector2) -> void:
	var anim: String
	if abs(dir.y) >= abs(dir.x):
		anim = "run_south" if dir.y > 0 else "run_north"
	else:
		anim = "run_east" if dir.x > 0 else "run_west"
	
	# Sólo llama a play() si cambia la animación (evita reiniciar frames)
	if sprite.animation != anim:
		sprite.play(anim)

func _play_idle() -> void:
	var anim: String
	if abs(last_dir.y) >= abs(last_dir.x):
		anim = "idle_south" if last_dir.y >= 0 else "idle_north"
	else:
		anim = "idle_east" if last_dir.x > 0 else "idle_west"
	if sprite.animation != anim:
		sprite.play(anim)

func _dist_to_player() -> float:
	if player == null:
		return INF
	return global_position.distance_to(player.global_position)
