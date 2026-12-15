extends Area2D
## An acorn. Touch it to collect it.

var time := 0.0


func _ready() -> void:
	add_to_group("acorns")     # lets the level count how many there are
	# A signal is a message. This one means "something entered my area".
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	time += delta
	$Picture.position.y = sin(time * 4.0 + position.x) * 4.0   # bob gently


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		Game.acorns += 1
		Game.play("acorn")
		queue_free()           # remove this acorn
