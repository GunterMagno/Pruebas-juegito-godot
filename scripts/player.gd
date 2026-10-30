extends CharacterBody2D

@export var speed = 300.0
@export var damage = 50.0
@export var health = 100.0
@export var dead: bool = false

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
@onready var area_2d: Area2D = $Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
		state_machine_character = animation_tree_character["parameters/playback"]
		state_machine_attack = animation_tree_attack["parameters/playback"]
		state_machine_attack.travel("idle")
		sprite_ataque.top_level = true

func _physics_process(delta: float) -> void:
	
	if dead != true and health <= 0:
		print("Has muerto")
		dead = true
	elif dead == true:
		speed = 0
		can_attack = false
	
		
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
			print("Funciona")
			state_machine_attack.travel("attack")
			if ray_cast_2d.is_colliding():
				var collider = ray_cast_2d.get_collider()
				var col_point = ray_cast_2d.get_collision_point()
				var local_col_point = to_local(col_point) # col point viene en parametros globales por eso se pasa a local
				damage_manager.do_damage(collider, damage)

func visual_get_hit():
	#Logica de cambiar shader para decir que te han dado un hit
	var material_shader = animated_sprite_2d.material
	if material_shader is ShaderMaterial:
		var tween = create_tween()
		material_shader.set_shader_parameter("flash_modifier", 1.0)
		tween.tween_property(material_shader, "shader_parameter/flash_modifier", 0.0, 0.15)

func _on_cooldown_timer_timeout() -> void:
	can_attack = true
	state_machine_attack.travel("idle")
