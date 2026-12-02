extends Node

func do_damage(target: Object, damage: float) -> Variant:
	if target == null:
		return null

	# Busca el nodo que realmente tiene vida (puede ser un padre del collider)
	var node = target if target is Node else null
	while node != null and (node.get("health") == null or node.get("dead") == null):
		node = node.get_parent()

	if node == null:
		return null

	if node.dead:
		return node.health

	node.health -= damage
	if node.has_method("visual_get_hit"):
		node.visual_get_hit()

	# Si la vida llega a cero, se dispara la muerte en el mismo golpe
	if node.health <= 0 and node.has_method("die"):
		node.die()

	print("vida de ", node.name, ": ", node.health)
	return node.health
