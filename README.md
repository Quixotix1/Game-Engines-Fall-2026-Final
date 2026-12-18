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

In this project, the implementation of the factory pattern primarily revolves around how the enemies shoot bullets. The below is the exact script for bullet firing in the enemy class.

```python
func try_shoot_bullet(chance: float):
	var roll = randf_range(0.0, 1.0)
	if roll < chance:
		Factory.spawn_scene(Constants.SCENE_PATHS.enemy_bullet, self.position, self.rotation)
```
Furthermore, when the factory needs to be cleared upon restart, the clear_spawner function is run in the RestartManager singleton which will be touched on below.
```python
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("space"):
		Factory.clear_spawner()
		get_tree().change_scene_to_file(Constants.SCENE_PATHS.main_scene)
```

## Singleton Pattern Architecture
<img width="1783" height="1078" alt="image" src="https://github.com/user-attachments/assets/1efa5942-f0af-4fb9-895e-de3e4f49882a" />

The singleton pattern is a way to assert that only a single instance of a script should exist, and to provide a global entry point to that script. Godot has a built-in architecture for this in its autoload system, enabling a developer to convert any Node-based object into a singleton entirely within the UI.

In this project, the implementation of the singleton pattern is, firstly, in the factory. The factory pattern is made entirely global and all objects that are spawned by the factory are abstracted via a "UID" which is Godot's way of storing file data. In order to access these UIDs, a Constants file stores scene paths to every object, using an easily memorable string parameter to store the file data.

```python
@abstract
class_name Constants

const SCENE_PATHS: Dictionary = {
	# Bullets
	"player_bullet" : "uid://dma2vf2qwrlt",
	"enemy_bullet" : "uid://csa2qefmnqf2a",
	
	# Scenes
	"main_scene" : "uid://dfi7sud2ms6ii",
	
	"null" : ""
}
```
The second singleton is an EventBus. This is simply a way of storing observers that need to be accessed globally, such as when an enemy dies to update the UI or when an enemy hits the wall to update its state.
```python
extends Node

var any_enemy_hits_wall: Observer = Observer.new() 
var enemy_dies: Observer = Observer.new()	
```
The last singleton is the RestartManager. This script, as outlined prior, simply allows the player to restart the game at any point by pressing [Spacebar] and clears the Factory each time (which is necessary as it is a singleton and would otherwise be preserved after changing scenes).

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

In this project, the implementation of the observer pattern is used primarily in Enemy logic. Firstly, as described prior, an observer is emitted when an enemy hits a wall in order to switch its direction. This is achieved in the EventBus and is subscribed to by every enemy in the scene in their LeftState and RightState (which will be defined below). Secondly, an observer is emitted when an enemy dies. In the current build, this updates the UI to add 100 score every time.

## State Pattern Architecture
```python
@abstract class_name EnemyState

extends RefCounted

var controller: Enemy

func _init(controller: Enemy) -> void:
	self.controller = controller

@abstract func update_motion(delta: float)
```
The State pattern is a way of delegating state switching logic to individual classes rather than using large switch/if clauses to parse the logic in one massive class. It is very useful for objects that have many states that need sound logic for swapping.

In each enemy, there is a reference to a state of type EnemyState as shown below. Every process update, the state updates the enemy's motion and checks whether the state should be switched.
```python
var state: EnemyState
var health_component: HealthComponent

func _ready() -> void:
	state = RightState.new(self)
	
	health_component = HealthComponent.new()
	health_component.set_max_health(1, true)
	health_component.dead.connect(_die)

func switch_state(new_state: EnemyState):
	state = new_state

func _process(delta: float) -> void:
	state.update_motion(delta)
	
	try_shoot_bullet(bullet_shot_chance * delta)
```
LeftState makes the controller move left using the custom TopDownController2D class (made by me). RightState does the opposite, and both emit the any_enemy_hits_wall observer when colliding with an object when get_slide_collision_count() is greater than 0. DownwardState is much simpler, moving down over some time given by Enemy.move_down_time before switching states according to the boolean Enemy.moving_right.
```python
class_name LeftState

extends EnemyState

var buffer: float = 1.0
var time_elapsed: float = 0.0

func _init(controller: Enemy) -> void:
	super._init(controller)
	EventBus.any_enemy_hits_wall.subscribe(switch_to_downward)

func update_motion(delta: float):
	time_elapsed += delta
	
	controller.move_controller(Vector2.LEFT)
	if time_elapsed < buffer:
		return
	if controller.get_slide_collision_count() > 0:
		EventBus.any_enemy_hits_wall.emit()

func switch_to_downward():
	controller.moving_right = true
	controller.switch_state(DownwardState.new(controller))
```
```python
class_name RightState

extends EnemyState

var buffer: float = 1.0
var time_elapsed: float = 0.0

func _init(controller: Enemy) -> void:
	super._init(controller)
	EventBus.any_enemy_hits_wall.subscribe(switch_to_downward)

func update_motion(delta: float):
	time_elapsed += delta
	
	controller.move_controller(Vector2.RIGHT)
	if time_elapsed < buffer:
		return
	if controller.get_slide_collision_count() > 0:
		EventBus.any_enemy_hits_wall.emit()

func switch_to_downward():
	controller.moving_right = false
	controller.switch_state(DownwardState.new(controller))
```
```python
class_name DownwardState

extends EnemyState

var time_elapsed: float = 0.0

func update_motion(delta: float):
	controller.move_controller(Vector2.DOWN)
	time_elapsed += delta
	if time_elapsed > controller.move_down_time:
		switch_to_horizontal()

func switch_to_horizontal():
	if controller.moving_right:
		controller.switch_state(RightState.new(controller))
	else:
		controller.switch_state(LeftState.new(controller))
```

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

In this project, the implementation of the object pooling pattern is used for the player's bullets. In truth, because I am fully aware this isn't a significant benefit, I only added it for one purpose and wanted to keep it deeply separated from most functionality that I knew would grow particularly complicated. In the Player class, when the player presses the "x" button (in this case, either [C] or [J]), a bullet would be pulled from the FactoryPool variable "bullet_pool" and set to the player's position. Because the bullet class handles velocity, this is all of the logic used for object pooling.
```python
func _process(delta: float) -> void:
	move_controller(Vector2(Input.get_axis("left", "right"), 0))
	if Input.is_action_just_pressed("x"):
		var bullet = bullet_pool.pull_from_pool()
		bullet.position = self.position
```

## Dirty Flag Architecture
```python
extends Control

@export var score_label: RichTextLabel

var score: int = 0
var update: bool = true

func _ready() -> void:
	EventBus.enemy_dies.subscribe(update_score)

func _process(delta: float) -> void:
	if not update:
		return
	score_label.set_text("Score: " + str(score))
	update = false

func update_score() -> void:
	score += 100
	update = true
```
The dirty flag implementation in this project is mostly limited to the UI Manager. When an observer is emitted that calls one of the necessary update functions in the UI (in this case, just the update_score() function), the flag is set to true and process is called once. Then, the update flag is set to false until it needs to be updated again. The implementation would grow more complex with the project, but the UI in this game is very simple and so not much is required to maintain it.

## Plugin Architecture
```HealthComponent.hpp
#pragma once

#include "godot_cpp/classes/ref_counted.hpp"

class HealthComponent : public godot::RefCounted {
    GDCLASS(HealthComponent, godot::RefCounted)

protected:
    static void _bind_methods();
private:
    bool is_dead = false;
    int max_health = -1;
    int current_health = -1;

    int get_max_health() const;
    void set_max_health(const int &health, bool also_set_current_health);
    void override_max_health(const int &health);

    void take_damage(int amount);
    void recover_damage(int amount);
    void revive(int revived_health);
};
```
```HealthComponent.cpp
#include "health_component.hpp"
#include "godot_cpp/classes/global_constants.hpp"
#include "godot_cpp/core/class_db.hpp"
#include "godot_cpp/core/gdextension_interface_loader.hpp"
#include "godot_cpp/core/property_info.hpp"

using namespace godot;

void HealthComponent::_bind_methods()
{
    ClassDB::bind_method(D_METHOD("take_damage", "amount"), &HealthComponent::take_damage);
    ClassDB::bind_method(D_METHOD("recover_damage", "amount"), &HealthComponent::recover_damage);
    ClassDB::bind_method(D_METHOD("revive", "revived_health"), &HealthComponent::revive);

    // getters and setters
    ClassDB::bind_method(D_METHOD("get_max_health"), &HealthComponent::get_max_health);
    ClassDB::bind_method(D_METHOD("set_max_health", "health", "also_set_current_health"), &HealthComponent::set_max_health);
    ClassDB::bind_method(D_METHOD("override_max_health", "health"), &HealthComponent::override_max_health);

    // properties
    ADD_PROPERTY(
        PropertyInfo(
            Variant::INT, 
            "max_health", 
            PROPERTY_HINT_RANGE, 
            "1,2147483647,1"
        ), 
        "override_max_health", 
        "get_max_health"
    );
    ADD_SIGNAL(
        MethodInfo(
            "took_damage", 
            PropertyInfo(Variant::INT, "remaining_health")
        )
    );
    ADD_SIGNAL(
        MethodInfo(
            "recovered_damage", 
            PropertyInfo(Variant::INT, "remaining_health")
        )
    );
    ADD_SIGNAL(MethodInfo("dead"));
}

int HealthComponent::get_max_health() const
{
    return max_health;
}

void HealthComponent::set_max_health(const int &health, bool also_set_current_health) 
{
    if (health < 1) {
        gdextension_interface::print_error(
            "HealthComponent.set_max_health parameter 'health' must be greater than zero.",
            "HealthComponent.set_max_health(health: int, also_set_current_health: bool)",
            "Godot-Component-System/src/health_component.cpp",
            38,
            true
        );
        return;
    }
    max_health = health;

    if (also_set_current_health) {
        current_health = health;
    }
    else if (current_health == -1) 
    {
        gdextension_interface::print_warning(
            "Warning: 'also_set_current_health' not enabled, but current_health has not been set. This may lead to undefined behaviour.",
            "HealthComponent.set_max_health(health: int, also_set_current_health: bool)",
            "Godot-Component-System/src/health_component.cpp",
            54,
            true
        );
    }
}

void HealthComponent::override_max_health(const int &health)
{
    gdextension_interface::print_warning(
        "Warning: Do not manually assign max_health unless strictly necessary. Use 'HealthComponent.set_max_health' for variable assignment.",
        "HealthComponent.override_max_health(health: int, also_set_current_health: bool)",
        "Godot-Component-System/src/health_component.cpp",
        66,
        true
    );
    max_health = health;
}

void HealthComponent::take_damage(int amount)
{
    if (is_dead) {
        gdextension_interface::print_warning(
            "Warning: HealthComponent.is_dead is true, but HealthComponent.take_damage is being used. Use 'HealthComponent.revive' to re-enable health modification.",
            "HealthComponent.take_damage(int amount)",
            "Godot-Component-System/src/health_component.cpp",
            38,
            true
        );
        return;
    }

    if (amount < 1) {
        gdextension_interface::print_error(
            "HealthComponent.take_damage parameter 'amount' must be greater than zero. Use 'HealthComponent.recover_damage' to increase current_health.",
            "HealthComponent.take_damage(int amount)",
            "Godot-Component-System/src/health_component.cpp",
            38,
            true
        );
        return;
    }

    current_health -= amount;
    emit_signal("took_damage", current_health);
    if (current_health <= 0) {
        current_health = 0;
        is_dead = true;
        emit_signal("dead");
    }
}

void HealthComponent::recover_damage(int amount)
{
    if (is_dead) {
        gdextension_interface::print_warning(
            "Warning: HealthComponent.is_dead is true, but HealthComponent.recover_damage is being used. Use 'HealthComponent.revive' to re-enable health modification.",
            "HealthComponent.take_damage(int amount)",
            "Godot-Component-System/src/health_component.cpp",
            38,
            true
        );
        return;
    }

    if (amount < 1) {
        gdextension_interface::print_error(
            "HealthComponent.take_damage parameter 'amount' must be greater than zero. Use 'HealthComponent.take_damage' to decrease current_health.",
            "HealthComponent.take_damage(int amount)",
            "Godot-Component-System/src/health_component.cpp",
            38,
            true
        );
        return;
    }
    current_health += amount;
    emit_signal("recovered_damage", current_health);
    if (current_health >= max_health) {
        current_health = max_health;
    }
}

void HealthComponent::revive(int revived_health) {
    if (!is_dead) {
        gdextension_interface::print_warning(
            "Warning: HealthComponent.is_dead is false, but HealthComponent.revive is being used. Use 'HealthComponent.take_damage' or 'HealthComponent.recover_damage' to modify health.",
            "HealthComponent.take_damage(int amount)",
            "Godot-Component-System/src/health_component.cpp",
            38,
            true
        );
        return;
    }

    current_health = revived_health;
    is_dead = false;
}
```
The above scripts are used as my plugin of choice. It is a HealthComponent I made that effectively enables the developer to add health assignment, management, and revival mechanics very easily. It is very deeply ingrained with error detection to avoid any unwanted behaviour and utilizes encapsulation in a way that isn't normally available in GD Script (including the entirely private is_dead and current_health variables).

The HealthComponent is used for the enemies and the player in this project. While none of the bodies in this game have more than one hitpoint, the destruction mechanism works fine as a means of detecting when an enemy or the player should be removed from the scene (i.e. destroyed).

```python
# snippet from player class
var health_component: HealthComponent

func _ready() -> void:
	health_component = HealthComponent.new()
	health_component.set_max_health(1, true)
	health_component.dead.connect(_die)
```
```python
# snippet from enemy class
var health_component: HealthComponent

func _ready() -> void:
	health_component = HealthComponent.new()
	health_component.set_max_health(1, true)
	health_component.dead.connect(_die)
```
## References
Win confetti animation: https://pixabay.com/gifs/congratulations-party-confetti-7600/

Tool used to parse GIF: https://ezgif.com/

Movement controller: My unreleased "Ultimate Programming Template" in Godot 4.7.
