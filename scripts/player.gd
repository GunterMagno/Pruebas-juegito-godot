extends CharacterBody2D

@export var speed = 300.0

@onready var animation_tree: AnimationTree = $AnimationTree
var state_machine

func _ready() -> void:
		state_machine = animation_tree["parameters/playback"]

func _physics_process(delta: float) -> void:
	var direction := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)

	if direction != Vector2.ZERO:
		velocity = direction.normalized() * speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()


	if Input.is_action_pressed("ui_down"):
		state_machine.travel("walk_south")
	elif Input.is_action_pressed("ui_up"):
		state_machine.travel("walk_north")
	elif Input.is_action_pressed("ui_left"):
		state_machine.travel("walk_west")
	elif Input.is_action_pressed("ui_right"):
		state_machine.travel("walk_east")
	
	if Input.is_action_just_released("ui_down"):
		state_machine.travel("idle_south")
	elif Input.is_action_just_released("ui_up"):
		state_machine.travel("idle_north")
	elif Input.is_action_just_released("ui_left"):
		state_machine.travel("idle_west")
	elif Input.is_action_just_released("ui_right"):
		state_machine.travel("idle_east")
