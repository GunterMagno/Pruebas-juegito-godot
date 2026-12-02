extends Node2D

## Controla la puntuación, el límite de enemigos y la pantalla de muerte.

@export var max_enemies: int = 8
@export var points_per_enemy: int = 50
@export var restart_delay: float = 3.0

@onready var score_label: Label = $HUD/ScoreLabel
@onready var death_overlay: Control = $HUD/DeathOverlay

var score: int = 0
var game_over: bool = false

func _ready() -> void:
	add_to_group("game")
	_update_score_label()

	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_signal("died"):
		player.died.connect(_on_player_died)

# Los spawners preguntan si todavía pueden crear enemigos
func can_spawn_enemy() -> bool:
	if game_over:
		return false
	return get_tree().get_nodes_in_group("enemy").size() < max_enemies

# Lo llama el enemigo al morir
func on_enemy_died(_enemy: Node) -> void:
	if game_over:
		return
	score += points_per_enemy
	_update_score_label()

func _update_score_label() -> void:
	if score_label:
		score_label.text = "PUNTOS: %d" % score

func _on_player_died() -> void:
	if game_over:
		return

	game_over = true

	# Deja ver el efecto gris del personaje antes de mostrar la interfaz
	await get_tree().create_timer(0.8).timeout

	if death_overlay:
		death_overlay.visible = true
		death_overlay.modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(death_overlay, "modulate:a", 1.0, 0.4)

	await get_tree().create_timer(restart_delay).timeout
	get_tree().reload_current_scene()
