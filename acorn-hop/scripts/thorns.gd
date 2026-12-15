extends Area2D
## Thorns. They hurt the squirrel and never move.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.hurt()
