extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func do_damage(target: Object, damage: float) -> Variant:
	if target.health != null and target.dead != true:
		print("La vida antes:", target.health)
		target.health -= damage
		if target.has_method("visual_get_hit"):
			target.visual_get_hit()
		print("La vida despues: ", target.health)
	elif target.dead == true:
		print("El enemigo esta muerto")
	else:
		print("No se le puede hacer daño, no tiene vida")
	return target.health
