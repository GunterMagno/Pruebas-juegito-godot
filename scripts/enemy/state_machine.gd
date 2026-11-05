class_name StateMachine
extends Node

# Estado con el que arranca el enemigo
@export var initial_state: State = null
var current_state: State = null
var states: Dictionary = {}

func _ready() -> void:
	# Registra cada hijo que sea un State y le inyecta la referencia a este StateMachine.
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.state_machine = self

	# Activa el estado inicial.
	if initial_state:
		initial_state.enter()
		current_state = initial_state

# Delega _process al estado activo.
func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

# Delega _physics_process al estado activo.
func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

# Cambia al estado indicado por nombre
# Llama a exit() en el estado saliente y a enter() en el nuevo.
func transition_to(target_state_name: String) -> void:
	if not states.has(target_state_name.to_lower()):
		push_warning("StateMachine: estado '%s' no encontrado." % target_state_name)
		return

	if current_state:
		current_state.exit()

	current_state = states[target_state_name.to_lower()]
	current_state.enter()
