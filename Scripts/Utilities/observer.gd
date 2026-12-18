class_name Observer

extends RefCounted

var connections: Array[Callable]

func subscribe(callable: Callable) -> void:
	if not callable.is_valid():
		push_error("Callable is invalid.")
		return
	if callable not in connections:
		connections.push_back(callable)

func unsubscribe(callable: Callable) -> void:
	var index = connections.rfind(callable)
	if index == -1:
		push_error("Callable does not exist in connections.")
		return
	connections.remove_at(index)

func emit(...args: Array) -> void:
	for callable in connections.duplicate(): # Duplicate the array to avoid iteration inconsistencies
		if callable.is_valid():
			callable.callv(args)
