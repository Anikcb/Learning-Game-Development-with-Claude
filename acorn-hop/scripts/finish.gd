extends Node2D
## The last screen. It shows how you did.


func _ready() -> void:
	$Text/Result.text = "Acorns %d of %d     Tumbles %d" % [Game.acorns_before, Game.acorns_possible, Game.tumbles]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		Game.new_game()
