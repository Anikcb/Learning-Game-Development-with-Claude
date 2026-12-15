extends CanvasLayer
## The text at the top of the screen. A CanvasLayer stays still
## while the camera moves around the level behind it.


func _process(_delta: float) -> void:
	$Acorns.text = "Acorns %d of %d" % [Game.acorns, Game.acorns_in_level]
	$Level.text = "Level %d of %d" % [Game.level + 1, Game.LEVELS.size()]
	$Tumbles.text = "Tumbles %d" % Game.tumbles
