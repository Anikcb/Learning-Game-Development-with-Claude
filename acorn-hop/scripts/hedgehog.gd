extends Area2D
## A hedgehog. It walks back and forth, and turns at walls and edges.

@export var speed := 80.0   ## Walking speed, in pixels per second

var direction := 1

# Rays are invisible feelers that report what they touch
@onready var floor_ray: RayCast2D = $FloorRay
@onready var wall_ray: RayCast2D = $WallRay


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	# Turn around if there is no floor ahead, or a wall in the way
	if not floor_ray.is_colliding() or wall_ray.is_colliding():
		_turn()
	position.x += direction * speed * delta


func _turn() -> void:
	direction = -direction
	$Picture.flip_h = direction < 0
	floor_ray.position.x = absf(floor_ray.position.x) * direction
	wall_ray.target_position.x = absf(wall_ray.target_position.x) * direction
	floor_ray.force_raycast_update()   # look again from the new side now
	wall_ray.force_raycast_update()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.hurt()
