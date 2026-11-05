extends State

func enter() -> void:
	# Nada especial al entrar; la animación la gestiona physics_update cada frame.
	pass

func exit() -> void:
	# Detenemos el movimiento al salir del estado.
	var enemy: CharacterBody2D = state_machine.owner
	enemy.velocity = Vector2.ZERO

func physics_update(delta: float) -> void:
	var enemy: CharacterBody2D = state_machine.owner

	# Si ya no ve al player, vuelve a Idle.
	if not enemy.can_see_player():
		state_machine.transition_to("IdleState")
		return

	var player: Node2D = enemy.get_player()
	if player == null:
		state_machine.transition_to("IdleState")
		return

	# Calculamos dirección hacia el player y movemos.
	var direction: Vector2 = (player.global_position - enemy.global_position).normalized()
	enemy.velocity = direction * enemy.speed
	enemy.move_and_slide()

	# Actualizamos la animación según la dirección de movimiento.
	_update_animation(enemy, direction)

func _update_animation(enemy: CharacterBody2D, direction: Vector2) -> void:
	var sprite: AnimatedSprite2D = enemy.get_node("AnimatedSprite2D")

	# Elegimos la animación de idle según la dirección
	var abs_x: float = abs(direction.x)
	var abs_y: float = abs(direction.y)

	if abs_y >= abs_x:
		if direction.y > 0:
			sprite.play("idle_south")
		else:
			sprite.play("idle_north")
	else:
		sprite.play("idle_east")
