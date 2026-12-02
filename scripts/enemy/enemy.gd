extends CharacterBody2D

@export var speed: float = 70.0
@export var damage: float = 20.0
@export var health: float = 100.0
@export var dead: bool = false
@export var detection_radius: float = 450.0
@export var lose_radius: float = 700.0
@export var attack_cooldown: float = 1.0
var attack_timer: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_manager = $"/root/DamageManager"

enum EnemyState { IDLE, CHASE }
var current_state: EnemyState = EnemyState.IDLE

var player: Node2D = null
var last_dir: Vector2 = Vector2.DOWN

func _ready() -> void:
	add_to_group("enemy")

	# Busca al player: primero por grupo, si no por ruta relativa en la escena
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0] as Node2D
	else:
		player = get_parent().get_node_or_null("Player") as Node2D

	if player == null:
		print("Enemy: no se encontró al Player. Comprueba que está en el grupo 'player' o se llama 'Player'.")

	sprite.play("idle_south")

func _physics_process(_delta: float) -> void:
	# Lógica de muerte
	if not dead and health <= 0:
		die()
		return
	if dead:
		return

	attack_timer = max(attack_timer - _delta, 0.0)
	_try_damage_player()

	match current_state:
		EnemyState.IDLE:
			_state_idle()
		EnemyState.CHASE:
			_state_chase()

# Estados
func _state_idle() -> void:
	velocity = Vector2.ZERO
	if _dist_to_player() <= detection_radius:
		current_state = EnemyState.CHASE

func _state_chase() -> void:
	if player == null or _dist_to_player() > lose_radius:
		velocity = Vector2.ZERO
		_play_idle()
		current_state = EnemyState.IDLE
		return

	var dir: Vector2 = (player.global_position - global_position).normalized()
	last_dir = dir
	velocity = dir * speed
	move_and_slide()
	_play_run(dir)

# Muerte
func die() -> void:
	if dead:
		return

	dead = true
	speed = 0
	velocity = Vector2.ZERO
	set_physics_process(false)

	# Desactiva el Area2D para no seguir haciendo daño
	var area := get_node_or_null("Area2D")
	if area:
		area.set_deferred("monitoring", false)
		area.set_deferred("monitorable", false)

	# Desactiva la colisión para que el cadáver no estorbe
	var collision := get_node_or_null("CollisionShape2D")
	if collision:
		collision.set_deferred("disabled", true)

	sprite.stop()

	print("El enemigo está muerto")

	# Suma puntos al juego
	var game = get_tree().get_first_node_in_group("game")
	if game and game.has_method("on_enemy_died"):
		game.on_enemy_died(self)

	# Shader de muerte: se vuelve gris y después desaparece
	var material_shader = sprite.material
	var tween = create_tween()
	if material_shader is ShaderMaterial:
		tween.tween_property(material_shader, "shader_parameter/desaturate", 1.0, 0.3)
	tween.tween_interval(0.4)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.8)
	tween.tween_callback(queue_free)

# Daño recibido (lo llama el DamageManager)
func visual_get_hit() -> void:
	var mat = sprite.material
	if mat is ShaderMaterial:
		var tween = create_tween()
		if health <= 0.0:
			mat.set_shader_parameter("flash_modifier", 1.0)
		else:
			tween.tween_interval(0.3)
			tween.tween_callback(func(): mat.set_shader_parameter("flash_modifier", 1.0))
		tween.tween_property(mat, "shader_parameter/flash_modifier", 0.0, 0.15)

# El enemigo toca al player (señal del Area2D)
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		damage_manager.do_damage(body, damage)

# Animaciones
func _play_run(dir: Vector2) -> void:
	var anim: String
	if abs(dir.y) >= abs(dir.x):
		anim = "run_south" if dir.y > 0 else "run_north"
	else:
		anim = "run_east" if dir.x > 0 else "run_west"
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

func _try_damage_player() -> void:
	if attack_timer > 0.0:
		return
	var area := get_node_or_null("Area2D")
	if area == null:
		return
	for body in area.get_overlapping_bodies():
		if body.is_in_group("player"):
			damage_manager.do_damage(body, damage)
			attack_timer = attack_cooldown
			break
