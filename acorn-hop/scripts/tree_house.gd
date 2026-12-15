extends Area2D
## The squirrel's home. Reaching it finishes the level.

var reached := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not reached:
		reached = true
		Game.play("goal")
		Game.next_level()
