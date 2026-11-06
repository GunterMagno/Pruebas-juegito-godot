extends Node

func do_damage(target: Object, damage: float) -> Variant:
	print("── do_damage ──")
	print("target: ", target)
	if target == null:
		return null
	
	var s = target.get_script()
	print("can_instantiate: ", s.can_instantiate())
	print("propiedades: ", s.get_script_property_list().map(func(p): return p.name))
	
	print("clase: ", target.get_class(), " | script: ", target.get_script())
	print("health: ", target.get("health"), " | dead: ", target.get("dead"))

	var node = target
	while node != null and (node.get("health") == null or node.get("dead") == null):
		node = node.get_parent() if node is Node else null

	if node == null:
		print("No se le puede hacer daño, no tiene vida")
		return null

	if node.dead:
		return node.health

	node.health -= damage
	if node.has_method("visual_get_hit"):
		node.visual_get_hit()
	print("vida de ", node.name, ": ", node.health)
	return node.health
