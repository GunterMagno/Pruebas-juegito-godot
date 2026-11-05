class_name State
extends Node

var state_machine: StateMachine = null

# Se llama al entrar en este estado.
func enter() -> void:
	pass

# Se llama al salir de este estado.
func exit() -> void:
	pass

# Equivalente a _process(delta), pero delegado desde el StateMachine.
func update(_delta: float) -> void:
	pass

# Equivalente a _physics_process(delta), pero delegado desde el StateMachine.
func physics_update(_delta: float) -> void:
	pass
