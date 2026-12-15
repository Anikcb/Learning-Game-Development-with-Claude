class_name Player
extends CharacterBody2D
## The squirrel. It runs, jumps, and returns to the start when it gets hurt.

# "@export" shows these in the Inspector, so you can change them without code.
@export var speed := 330.0          ## Running speed, in pixels per second
@export var acceleration := 2600.0  ## How quickly it reaches that speed
@export var jump_power := 840.0     ## Upward speed at the start of a jump
@export var fall_limit := 1000.0    ## The fastest it can fall

const COYOTE_TIME := 0.1   # you can still jump this long after leaving an edge
const BUFFER_TIME := 0.12  # a jump pressed this early still counts on landing

var coyote := 0.0
var buffer := 0.0
var hurt_time := 0.0       # above zero while the squirrel is dizzy
var start := Vector2.ZERO  # where to return to
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var camera: Camera2D = $Camera


func _ready() -> void:
	start = position


# Godot runs this 60 times a second. It is the "update" step of the game loop.
func _physics_process(delta: float) -> void:
	if hurt_time > 0.0:
		hurt_time -= delta
		if hurt_time <= 0.0:
			_return_to_start()
		return

	# Gravity pulls down a little more every step
	velocity.y = minf(velocity.y + gravity * delta, fall_limit)

	# Running. "direction" is -1 for left, 1 for right and 0 for neither.
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)

	_handle_jump(delta)
	move_and_slide()       # move, and stop at floors and walls
	_animate(direction)


func _handle_jump(delta: float) -> void:
	coyote = COYOTE_TIME if is_on_floor() else coyote - delta
	buffer = BUFFER_TIME if Input.is_action_just_pressed("jump") else buffer - delta

	if buffer > 0.0 and coyote > 0.0:
		velocity.y = -jump_power   # minus, because y grows downward
		buffer = 0.0
		coyote = 0.0
		Game.play("jump")

	# Letting go early cuts the jump short: tap for a hop, hold for a leap
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.45


func _animate(direction: float) -> void:
	if direction != 0.0:
		sprite.flip_h = direction < 0.0
	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0.0:
		sprite.play("run")
	else:
		sprite.play("idle")


## Thorns, hedgehogs and deep falls all call this.
func hurt() -> void:
	if hurt_time > 0.0:
		return                 # already hurt
	hurt_time = 0.6
	Game.tumbles += 1
	Game.play("hurt")
	sprite.play("hurt")


func _return_to_start() -> void:
	position = start
	velocity = Vector2.ZERO
	coyote = 0.0
	buffer = 0.0
	camera.reset_smoothing()   # jump straight there instead of gliding back
