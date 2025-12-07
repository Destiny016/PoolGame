extends RigidBody3D

@export var move_speed: float = 4.0
@export var rotate_speed: float = 1.5
@export var max_shot_force: float = 5.0
@export var cue_height: float = 0.10
@export var cue_ball_path: NodePath

var cue_ball: RigidBody3D
var is_charging := false
var shot_charge := 0.0

func _ready() -> void:
	gravity_scale = 0.0  # don't let physics pull the cue down
	if cue_ball_path != NodePath():
		cue_ball = get_node(cue_ball_path) as RigidBody3D


func _physics_process(delta: float) -> void:
	_handle_movement(delta)
	_handle_rotation(delta)
	_handle_shot(delta)

	# keep cue hovering at fixed height
	var t := global_transform
	t.origin.y = cue_height
	global_transform = t


func _handle_movement(delta: float) -> void:
	var input_vec := Vector3.ZERO

	if Input.is_action_pressed("move_forward"):
		input_vec.z -= 1.0
	if Input.is_action_pressed("move_backward"):
		input_vec.z += 1.0
	if Input.is_action_pressed("move_left"):
		input_vec.x -= 1.0
	if Input.is_action_pressed("move_right"):
		input_vec.x += 1.0

	if input_vec.length() > 0.0:
		input_vec = input_vec.normalized() * move_speed * delta

		# move relative to cue orientation (−Z is forward)
		var basis := global_transform.basis
		var move_world := basis.x * input_vec.x + basis.z * input_vec.z

		var t := global_transform
		t.origin += move_world
		global_transform = t


func _handle_rotation(delta: float) -> void:
	var yaw := 0.0
	if Input.is_action_pressed("rotate_left"):
		yaw += rotate_speed * delta
	if Input.is_action_pressed("rotate_right"):
		yaw -= rotate_speed * delta

	if yaw != 0.0:
		rotate_y(yaw)


func _handle_shot(delta: float) -> void:
	if Input.is_action_just_pressed("charge_shot"):
		is_charging = true

	if Input.is_action_pressed("charge_shot") and is_charging:
		shot_charge = clamp(shot_charge + delta * 3.0, 0.0, max_shot_force)

	if Input.is_action_just_released("charge_shot") and is_charging:
		_fire_shot()
		shot_charge = 0.0
		is_charging = false


func _fire_shot() -> void:
	if cue_ball == null:
		return

	var forward := -global_transform.basis.z.normalized()
	cue_ball.apply_impulse(forward * shot_charge)
