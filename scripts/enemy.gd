extends CharacterBody2D

@export var speed = 100.0
@export var damage = 20.0
@export var health = 100.0
@export var dead: bool = false

@onready var animation_tree_character: AnimationTree = $AnimationTree
var state_machine_character

@onready var animation_tree_attack: AnimationTree = $RayCast2D/AnimationTree
var state_machine_attack
@onready var sprite_ataque: AnimatedSprite2D = $RayCast2D/SpriteAtaque
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


# @onready var cooldown_timer: Timer = $CooldownTimer
@onready var ray_cast_2d: RayCast2D = $RayCast2D
var can_attack: bool = true
@export var ray_length = 120

@onready var damage_manager: DamageManager = $"/root/DamageManager"

@onready var player: CharacterBody2D = $"../Player"
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	'''
		state_machine_character = animation_tree_character["parameters/playback"]
		state_machine_attack = animation_tree_attack["parameters/playback"]
		state_machine_attack.travel("idle")
		sprite_ataque.top_level = true
	'''
	
func _physics_process(delta: float) -> void:
	
	if dead != true and health <= 0:
		print("El enemigo está muerto")
		dead = true
	elif dead == true:
		speed = 0
		can_attack = false
	
	if player:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
		move_and_slide()
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	print(body)
	damage_manager.do_damage(body, damage)
	
	
func visual_get_hit():
	#Logica de cambiar shader para decir que te han dado un hit
	var material_shader = animated_sprite_2d.material
	if material_shader is ShaderMaterial:
		var tween = create_tween()
		material_shader.set_shader_parameter("flash_modifier", 1.0)
		tween.tween_property(material_shader, "shader_parameter/flash_modifier", 0.0, 0.15)
		
'''
	# Logica de cambio de animaciones
	
	state_machine_character.travel("walk_south")
	state_machine_character.travel("walk_north")
	state_machine_character.travel("walk_west")
	state_machine_character.travel("walk_east")
	
	state_machine_character.travel("idle_south")
	state_machine_character.travel("idle_north")
	state_machine_character.travel("idle_west")
	state_machine_character.travel("idle_east")
'''
