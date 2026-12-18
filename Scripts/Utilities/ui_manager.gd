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
