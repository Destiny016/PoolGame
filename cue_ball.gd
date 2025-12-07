extends RigidBody3D

@export var table_min_x: float = -1.0
@export var table_max_x: float = 1.0
@export var table_min_z: float = -2.0
@export var table_max_z: float = 2.0
@export var table_height: float = 0.10  # height of the felt
@export var fall_y_threshold: float = -0.5  # if ball goes below this, we respawn

var last_safe_position: Vector3

func _ready() -> void:
	# Start with current spawn as safe position
	last_safe_position = global_transform.origin


func _physics_process(delta: float) -> void:
	var pos := global_transform.origin

	# If the ball is roughly at table height and within X/Z bounds,
	# treat this as a "safe" on-table position.
	if abs(pos.y - table_height) < 0.2 \
	and pos.x > table_min_x and pos.x < table_max_x \
	and pos.z > table_min_z and pos.z < table_max_z:
		last_safe_position = pos

	# If it fell off the world (below threshold), respawn
	if pos.y < fall_y_threshold:
		_respawn_to_last_safe()


func _respawn_to_last_safe() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO

	var t := global_transform
	t.origin = last_safe_position
	global_transform = t
