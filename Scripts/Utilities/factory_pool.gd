class_name FactoryPool

extends Node

var object: PackedScene
var pool: Array[Node] = []

## TO ADD OBJECTS:
# var new_object = object.instantiate()
# FactoryPool.add_child(object)
# FactoryPool.add_to_pool(object)

func add_to_pool(new_object: Node) -> void:
	pool.append(new_object)
	new_object.set_process(false)
	new_object.set_physics_process(false)
	new_object.hide()

func pull_from_pool() -> Node:
	var retrieved_object: Node
	if pool.is_empty():
		retrieved_object = object.instantiate()
		add_child(retrieved_object)
	else:
		retrieved_object = pool.pop_back()
	retrieved_object.set_process(true)
	retrieved_object.set_physics_process(true)
	retrieved_object.show()
	return retrieved_object
