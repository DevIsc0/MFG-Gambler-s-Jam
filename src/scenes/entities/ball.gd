extends RigidBody2D

func _physics_process(delta: float) -> void:
	var colliding_bodies = get_colliding_bodies()
	for body in colliding_bodies:
		body as StaticBody2D
		velocity += body.get_normal * 20
