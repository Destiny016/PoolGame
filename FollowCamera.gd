extends Camera3D

@export var target_path: NodePath
@export var follow_distance: float = 1.8    # closer to cue
@export var height: float = 0.6             # little above the table height
@export var lerp_speed: float = 10.0        # fast but smooth following

var target: Node3D

func _ready() -> void:
	if target_path != NodePath():
		target = get_node(target_path) as Node3D


func _process(delta: float) -> void:
	if target == null:
		return

	# Get cue transform & forward direction (negative Z)
	var t := target.global_transform
	var forward := -t.basis.z.normalized()

	# Desired camera spot: behind cue
	var desired_pos := t.origin - forward * follow_distance
	desired_pos.y += height

	# Smooth follow
	global_transform.origin = global_transform.origin.lerp(desired_pos, lerp_speed * delta)

	# Camera should look in front of the cue, not at itself
	var look_target := t.origin + forward * 2.0
	look_at(look_target, Vector3.UP)
