extends Node2D
## Every level uses this script. It looks at what you placed in the level
## and sets up the counter, the camera and the fall check to match.

@onready var tiles: TileMapLayer = $Tiles
@onready var player: Player = $Player

var bottom := 0.0


func _ready() -> void:
	Game.acorns = 0
	Game.acorns_in_level = get_tree().get_nodes_in_group("acorns").size()

	# Stop the camera at the ends of the painted tiles, however big the level is
	var area := tiles.get_used_rect()        # measured in tiles
	var size := tiles.tile_set.tile_size
	bottom = area.end.y * size.y
	player.camera.limit_left = area.position.x * size.x
	player.camera.limit_right = area.end.x * size.x
	player.camera.limit_bottom = int(bottom)
	player.camera.reset_smoothing()


func _physics_process(_delta: float) -> void:
	if player.position.y > bottom + 80.0:    # fell into a gap
		player.hurt()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
