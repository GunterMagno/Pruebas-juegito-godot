extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func take_target_health(target: Object):
	if target.is_class("Enemy"):
		if target.get("health"):
			return target.health
	else:
		return null

func do_damage(target: Object, damage: float) -> float:
	var health = take_target_health(target)
	if health != null:
		health -= damage
	else:
		print("no se le puede hacer daño, no tiene vida")
	return health
