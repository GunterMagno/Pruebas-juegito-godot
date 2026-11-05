extends CharacterBody2D

@export var speed = 100.0
@export var damage = 20.0
@export var health = 100.0
@export var dead: bool = false
@export var detection_radius: float = 200.0  # Distancia para empezar a perseguir
@export var lose_radius: float = 300.0        # Distancia para dejar de perseguir

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var damage_manager: DamageManager = $"/root/DamageManager"
@onready var player: CharacterBody2D = $"../Player"

# FSM simple
enum EnemyState { IDLE, CHASE }
var current_state: EnemyState = EnemyState.IDLE
var last_dir: Vector2 = Vector2.DOWN

func _ready() -> void:
	animated_sprite_2d.play("idle_south")

func _physics_process(_delta: float) -> void:
	# Lógica de muerte
	if not dead and health <= 0:
		_die()
		return
	if dead:
		return

	# FSM
	match current_state:
		EnemyState.IDLE:
			_state_idle()
		EnemyState.CHASE:
			_state_chase()

# ── Estados ───────────────────────────────────────────────────────────────────
func _state_idle() -> void:
	velocity = Vector2.ZERO
	if _dist_to_player() <= detection_radius:
		current_state = EnemyState.CHASE

func _state_chase() -> void:
	if _dist_to_player() > lose_radius:
		velocity = Vector2.ZERO
		_play_idle()
		current_state = EnemyState.IDLE
		return

	var dir: Vector2 = (player.global_position - global_position).normalized()
	last_dir = dir
	velocity = dir * speed
	move_and_slide()
	_play_run(dir)

# ── Muerte ────────────────────────────────────────────────────────────────────
func _die() -> void:
	dead = true
	speed = 0
	velocity = Vector2.ZERO
	# Desactiva el Area2D para no seguir haciendo daño
	var area := get_node_or_null("Area2D")
	if area:
		area.monitoring = false
	print("El enemigo está muerto")
	# Aquí puedes añadir animación de muerte o queue_free()

# ── Daño recibido (llamado por el player via DamageManager) ───────────────────
func visual_get_hit() -> void:
	var mat = animated_sprite_2d.material
	if mat is ShaderMaterial:
		var tween = create_tween()
		mat.set_shader_parameter("flash_modifier", 1.0)
		tween.tween_property(mat, "shader_parameter/flash_modifier", 0.0, 0.15)

# ── El enemigo toca al player (Area2D signal) ─────────────────────────────────
func _on_area_2d_body_entered(body: Node2D) -> void:
	damage_manager.do_damage(body, damage)

# ── Animaciones ───────────────────────────────────────────────────────────────
func _play_run(dir: Vector2) -> void:
	var anim: String
	if abs(dir.y) >= abs(dir.x):
		anim = "run_south" if dir.y > 0 else "run_north"
	else:
		anim = "run_east" if dir.x > 0 else "run_west"
	if animated_sprite_2d.animation != anim:
		animated_sprite_2d.play(anim)

func _play_idle() -> void:
	var anim: String
	if abs(last_dir.y) >= abs(last_dir.x):
		anim = "idle_south" if last_dir.y >= 0 else "idle_north"
	else:
		anim = "idle_east" if last_dir.x > 0 else "idle_west"
	if animated_sprite_2d.animation != anim:
		animated_sprite_2d.play(anim)

# ── Helper ────────────────────────────────────────────────────────────────────
func _dist_to_player() -> float:
	if player == null:
		return INF
	return global_position.distance_to(player.global_position)
