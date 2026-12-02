extends CharacterBody2D

signal died
signal health_changed(current: float, maximum: float)

@export var speed = 300.0
@export var damage = 50.0
@export var max_health: float = 100.0
@export var health = 100.0
@export var dead: bool = false
@export var attack_width: float = 64.0

@onready var animation_tree_character: AnimationTree = $AnimationTree
var state_machine_character

@onready var animation_tree_attack: AnimationTree = $RayCast2D/AnimationTree
var state_machine_attack
@onready var sprite_ataque: AnimatedSprite2D = $RayCast2D/SpriteAtaque

@onready var cooldown_timer: Timer = $CooldownTimer
@onready var ray_cast_2d: RayCast2D = $RayCast2D
var can_attack: bool = true
@export var ray_length = 120

@onready var damage_manager: DamageManager = $"/root/DamageManager"
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("player")
	state_machine_character = animation_tree_character["parameters/playback"]
	state_machine_attack = animation_tree_attack["parameters/playback"]
	state_machine_attack.travel("idle")
	sprite_ataque.top_level = true
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	if dead:
		return

	if health <= 0:
		die()
		return

	# Raycast se mueve con el raton, con una longitud fija
	var mouse_direction = ray_cast_2d.get_local_mouse_position().normalized()
	ray_cast_2d.target_position = mouse_direction * ray_length

	# Logica de movimiento
	var direction := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)

	if direction != Vector2.ZERO:
		velocity = direction.normalized() * speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	# Logica de cambio de animaciones
	if Input.is_action_pressed("ui_down"):
		state_machine_character.travel("walk_south")
	elif Input.is_action_pressed("ui_up"):
		state_machine_character.travel("walk_north")
	elif Input.is_action_pressed("ui_left"):
		state_machine_character.travel("walk_west")
	elif Input.is_action_pressed("ui_right"):
		state_machine_character.travel("walk_east")

	if Input.is_action_just_released("ui_down"):
		state_machine_character.travel("idle_south")
	elif Input.is_action_just_released("ui_up"):
		state_machine_character.travel("idle_north")
	elif Input.is_action_just_released("ui_left"):
		state_machine_character.travel("idle_west")
	elif Input.is_action_just_released("ui_right"):
		state_machine_character.travel("idle_east")

	if can_attack:
		sprite_ataque.global_position = ray_cast_2d.global_position
		sprite_ataque.rotation = mouse_direction.angle()
		sprite_ataque.global_position = to_global(ray_cast_2d.target_position / 2.0)

	# Logica de ataque
	if Input.is_action_pressed("attack"):

		if can_attack:
			can_attack = false
			cooldown_timer.start()
			state_machine_attack.travel("attack")
			_damage_enemies_in_attack_area()

func _damage_enemies_in_attack_area() -> void:
	var space := get_world_2d().direct_space_state
	var direction := ray_cast_2d.target_position.normalized()
	if direction == Vector2.ZERO:
		return

	# Rectángulo que cubre el alcance del ataque y su ancho.
	var shape := RectangleShape2D.new()
	shape.size = Vector2(ray_length, attack_width)

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(direction.angle(), global_position + direction * (ray_length * 0.5))
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]

	var hits := space.intersect_shape(query, 32)

	# Recolecta enemigos únicos dentro del área.
	var enemies: Array[Node2D] = []
	for hit in hits:
		var target := _find_damageable(hit.collider) as Node2D
		if target == null or target == self:
			continue
		if not target.is_in_group("enemy"):
			continue
		if not enemies.has(target):
			enemies.append(target)

	# Los propios enemigos no bloquean la línea de visión: solo los muros.
	var exclude: Array[RID] = [get_rid()]
	for enemy in enemies:
		var body := enemy as CollisionObject2D
		if body:
			exclude.append(body.get_rid())

	for enemy in enemies:
		var ray := PhysicsRayQueryParameters2D.create(global_position, enemy.global_position, 1, exclude)
		var wall_hit := space.intersect_ray(ray)
		if wall_hit.is_empty():
			damage_manager.do_damage(enemy, damage)

func _find_damageable(node: Object) -> Node:
	var current := node as Node
	while current != null and (current.get("health") == null or current.get("dead") == null):
		current = current.get_parent()
	return current

func visual_get_hit():
	# Flash blanco al recibir daño
	var material_shader = animated_sprite_2d.material
	if material_shader is ShaderMaterial:
		var tween = create_tween()
		material_shader.set_shader_parameter("flash_modifier", 1.0)
		tween.tween_property(material_shader, "shader_parameter/flash_modifier", 0.0, 0.15)

	health_changed.emit(max(health, 0.0), max_health)

func die() -> void:
	if dead:
		return

	dead = true
	speed = 0
	velocity = Vector2.ZERO
	can_attack = false
	cooldown_timer.stop()

	# Evita que siga recibiendo daño mientras se reproduce la muerte
	var collision := get_node_or_null("CollisionShape2D")
	if collision:
		collision.set_deferred("disabled", true)

	# Detiene las animaciones y oculta el efecto de ataque
	animation_tree_character.active = false
	animation_tree_attack.active = false
	animated_sprite_2d.stop()
	sprite_ataque.visible = false
	ray_cast_2d.enabled = false

	print("Has muerto")

	# Avisa al juego para que muestre la interfaz y reinicie
	health_changed.emit(0.0, max_health)
	died.emit()

	# Shader de muerte: se vuelve gris y después desaparece
	var material_shader = animated_sprite_2d.material
	var tween = create_tween()
	if material_shader is ShaderMaterial:
		tween.tween_property(material_shader, "shader_parameter/desaturate", 1.0, 0.3)
	tween.tween_interval(0.4)
	tween.tween_property(animated_sprite_2d, "modulate:a", 0.0, 0.8)

func _on_cooldown_timer_timeout() -> void:
	can_attack = true
	state_machine_attack.travel("idle")
