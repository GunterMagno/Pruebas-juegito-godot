extends State

func enter() -> void:
	# Al entrar en Idle reproducimos la animación parada.
	var enemy: CharacterBody2D = state_machine.owner
	var sprite: AnimatedSprite2D = enemy.get_node("AnimatedSprite2D")
	sprite.play("idle_south")

func physics_update(_delta: float) -> void:
	var enemy: CharacterBody2D = state_machine.owner
	# Comprueba si el player está dentro del radio de detección.
	if enemy.can_see_player():
		state_machine.transition_to("ChaseState")
