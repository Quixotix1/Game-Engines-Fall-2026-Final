extends Node

var object: PackedScene
var pool: Array[Node] = []

## TO ADD OBJECTS:
# var new_object = object.instantiate()
# FactoryPool.add_child(object)
# FactoryPool.add_to_pool(object)

func add_to_pool(object: Node) -> void:
	pool.append(object)
	object.set_process(false)
	object.set_physics_process(false)
	object.collider.disabled = true
	object.hide()

func pull_from_pool() -> Node:
	var retrieved_object: Node
	if pool.is_empty():
		retrieved_object = object.instantiate()
		add_child(retrieved_object)
	else:
		object = pool.pop_back()
	object.collider.disabled = false
	object.set_process(true)
	object.set_physics_process(true)
	object.show()
	return retrieved_object
