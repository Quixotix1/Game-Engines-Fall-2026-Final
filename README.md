# Game Engines Fall 2026 Final
A Godot project made for the final exam of the Game Engines class in Fall 2026 for professor Marcus Vine.

## Factory Pattern Architecture
### Factory.gd
```python
class_name Factory

extends Node

func clear_spawner() -> void:
	for child in get_children():
		child.queue_free()

func spawn_scene(object_identifier: String, position: Vector3, rotation: Vector3, _parent := self):
	var new_scene = load(object_identifier).instantiate()
	new_scene.position = position
	new_scene.rotation = rotation

	_parent.add_child(new_scene)
```
The factory pattern is simply a way to abstract construction architecture away from individual scripts, decoupling the classes from the objects they need to construct.

In this project, the implementation of the factory pattern is [TBD].

## Singleton Pattern Architecture
[SCREENSHOT OF GLOBALS]
The singleton pattern is a way to assert that only a single instance of a script should exist, and to provide a global entry point to that script. Godot has a built-in architecture for this in its autoload system, enabling a developer to convert any Node-based object into a singleton entirely within the UI.

In this project, the implementation of the singleton pattern is [TBD].

## Observer Pattern Architecture
```python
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
```
The observer pattern is a one-to-many connection system that allows functions to subscribe and unsubscribe from the event and allows scripts to publish/emit/notify subscribers of the event occuring. It should be known that an observer pattern already exists in Godot via the "signal" system which is already deeply connected to every Node in Godot by default.

In this project, the implementation of the observer pattern is [TBD]. 

## Object Pooling Architecture
```python
class_name FactoryPool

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
```
The object pooling architecture is an optimization mechanism that creates and pulls objects from a pre-generated pool, avoiding outright object destruction in favour of deactivating/disabling the object for later. While very efficient in Unity and Unreal Engine among other engines, Godot projects do not benefit substantially from object pooling as construction/destruction is very lightweight and objects are fundamentally organized in such a way that makes object pooling mostly obsolete.

In this project, the implementation of the object pooling pattern is [TBD]. 
