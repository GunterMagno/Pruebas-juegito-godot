extends CharacterBody2D

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var attacking: bool = false
const SPEED = 300.0


func _physics_process(delta: float) -> void:
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("ui_left", "ui_right","ui_up","ui_down")
	if direction and not attacking:
		velocity = direction + SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)
		animation_tree.set_process()

	move_and_slide()

func _change_animation(direction: String) -> void:
	a
	
	
func attack(direction: String) -> void:
	a
