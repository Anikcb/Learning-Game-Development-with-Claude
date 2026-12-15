extends Node
## Things the whole game shares: which level we are on, the counts, and sounds.
## It is an "autoload": Godot starts it first and keeps it when the level changes,
## so any script can use it by writing Game.

const LEVELS := [
	"res://levels/level_1.tscn",
	"res://levels/level_2.tscn",
	"res://levels/level_3.tscn",
]

const SOUNDS := {
	"jump": preload("res://sounds/jump.wav"),
	"acorn": preload("res://sounds/acorn.wav"),
	"hurt": preload("res://sounds/hurt.wav"),
	"goal": preload("res://sounds/goal.wav"),
}

var level := 0             # 0 is the first level
var acorns := 0            # collected in this level
var acorns_in_level := 0   # how many this level has
var acorns_before := 0     # collected in the levels already finished
var acorns_possible := 0   # how many those levels had
var tumbles := 0           # times the squirrel got hurt


func new_game() -> void:
	level = 0
	acorns_before = 0
	acorns_possible = 0
	tumbles = 0
	_open_level()


func next_level() -> void:
	acorns_before += acorns
	acorns_possible += acorns_in_level
	level += 1
	if level < LEVELS.size():
		_open_level()
	else:
		_open_scene("res://scenes/finish.tscn")


func _open_level() -> void:
	_open_scene(LEVELS[level])


func _open_scene(path: String) -> void:
	# "Deferred" waits for a safe moment. Godot does not allow the level
	# to be removed while it is still working out collisions.
	get_tree().change_scene_to_file.call_deferred(path)


func play(sound: String) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[sound]
	player.volume_db = -6
	player.finished.connect(player.queue_free)   # tidy up when it ends
	add_child(player)
	player.play()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
