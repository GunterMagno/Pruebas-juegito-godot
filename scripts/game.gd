extends Node2D

## Controla la puntuación, la vida, el límite de enemigos y la pantalla de muerte.

const LEADERBOARD_PATH := "user://leaderboard.json"
const LEADERBOARD_MAX_ENTRIES := 10
const LEADERBOARD_VISIBLE_ENTRIES := 5

@export var max_enemies: int = 8
@export var points_per_enemy: int = 50
@export var restart_delay: float = 3.0

@onready var score_label: Label = $HUD/ScoreLabel
@onready var health_label: Label = $HUD/HealthLabel
@onready var death_overlay: Control = $HUD/DeathOverlay
@onready var result_label: Label = $HUD/DeathOverlay/Center/VBox/ScoreResult
@onready var leaderboard_label: Label = $HUD/DeathOverlay/Center/VBox/Leaderboard

var score: int = 0
var game_over: bool = false
var leaderboard: Array[int] = []

func _ready() -> void:
	add_to_group("game")
	_update_score_label()
	_load_leaderboard()
	_update_leaderboard_label()

	var player = get_tree().get_first_node_in_group("player")
	if player:
		if player.has_signal("died"):
			player.died.connect(_on_player_died)
		if player.has_signal("health_changed"):
			player.health_changed.connect(_on_player_health_changed)
		_update_health_label(player.health, player.max_health)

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

func _on_player_health_changed(current: float, maximum: float) -> void:
	_update_health_label(current, maximum)

func _update_health_label(current: float, maximum: float) -> void:
	if health_label == null:
		return
	health_label.text = "VIDA: %d / %d" % [int(round(current)), int(round(maximum))]
	health_label.modulate = Color(1, 1, 1) if current > maximum * 0.3 else Color(1, 0.45, 0.45)

func _on_player_died() -> void:
	if game_over:
		return

	game_over = true
	_record_score()
	_update_result_label()

	# Deja ver el efecto gris del personaje antes de mostrar la interfaz
	await get_tree().create_timer(0.8).timeout

	if death_overlay:
		death_overlay.visible = true
		death_overlay.modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(death_overlay, "modulate:a", 1.0, 0.4)

	await get_tree().create_timer(restart_delay).timeout
	get_tree().reload_current_scene()

func _update_result_label() -> void:
	if result_label:
		result_label.text = "PUNTUACIÓN: %d" % score

# Leaderboard persistente en user://leaderboard.json
func _load_leaderboard() -> void:
	leaderboard.clear()
	if not FileAccess.file_exists(LEADERBOARD_PATH):
		return

	var file := FileAccess.open(LEADERBOARD_PATH, FileAccess.READ)
	if file == null:
		return

	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) == TYPE_ARRAY:
		for value in data:
			if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
				leaderboard.append(int(value))

	leaderboard.sort()
	leaderboard.reverse()
	if leaderboard.size() > LEADERBOARD_MAX_ENTRIES:
		leaderboard.resize(LEADERBOARD_MAX_ENTRIES)

func _save_leaderboard() -> void:
	var file := FileAccess.open(LEADERBOARD_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar la leaderboard en %s" % LEADERBOARD_PATH)
		return
	file.store_string(JSON.stringify(leaderboard))

func _record_score() -> void:
	leaderboard.append(score)
	leaderboard.sort()
	leaderboard.reverse()
	if leaderboard.size() > LEADERBOARD_MAX_ENTRIES:
		leaderboard.resize(LEADERBOARD_MAX_ENTRIES)
	_save_leaderboard()
	_update_leaderboard_label()

func _update_leaderboard_label() -> void:
	if leaderboard_label == null:
		return

	var lines: Array[String] = ["MEJORES PUNTUACIONES"]
	if leaderboard.is_empty():
		lines.append("Aún no hay partidas")
	else:
		var count := mini(leaderboard.size(), LEADERBOARD_VISIBLE_ENTRIES)
		for i in count:
			lines.append("%d. %d pts" % [i + 1, leaderboard[i]])

	leaderboard_label.text = "\n".join(lines)
