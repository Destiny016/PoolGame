extends Area3D

@export var cueball_respawn_position: Vector3 = Vector3(0, 0.10, 0)

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D:
		# Cue ball: respawn instead of delete
		if body.name == "CueBall":
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			var t = body.global_transform
			t.origin = cueball_respawn_position
			body.global_transform = t
		# Other balls: remove from game
		elif body.name.begins_with("Ball_"):
			body.queue_free()
