extends CharacterBody2D

const LIMBS: int = 11
const HOOK_RANGE: float = 220.0
const HOOK_SPEED: Vector2 = Vector2(0.5, 0.5)

var mouse_dir: Vector2
var mouse_pos: Vector2
var mass: float = 1

var rest_length = 5.0
var stiffness = 2.0
var damping = 2.0

var hook_point_preload = preload("res://src/scenes/entities/hook_point.tscn")

@onready var raycast = %RayCast2D as RayCast2D
@onready var limb_controller = %LimbController as Marker2D


func _physics_process(delta: float) -> void:
	mouse_pos = get_global_mouse_position() - global_position
	mouse_dir = position.direction_to(get_global_mouse_position())
	raycast.target_position = mouse_pos
	
	if Input.is_action_just_pressed("grab"):
		reach()
	
	apply_hook_forces(delta)
	move_and_slide()






func reach():
	var hook_point_scene = hook_point_preload.instantiate() as Marker2D
	var collision_point: Vector2
	
	if raycast.is_colliding():
		collision_point = raycast.get_collision_point()
		print(collision_point.distance_to(global_position))
		
		if collision_point.distance_to(global_position) <= HOOK_RANGE:
			#print(collision_point)
			hook_point_scene.global_position = collision_point
			limb_controller.add_child(hook_point_scene)






func apply_hook_forces(delta):
	var hook_pos: Vector2
	var hooked_body: Object
	
	for active_hook_point in limb_controller.get_children():
		#checks if hook_point is active
		if active_hook_point.is_visible and active_hook_point is HookPoint:
			if raycast.get_collider() == RigidBody2D:
				hooked_body = raycast.get_collider()
			hook_pos = active_hook_point.global_position
			hook_force(hook_pos, hooked_body, delta)

func hook_force(hook_pos: Vector2, hooked_body: RigidBody2D, delta):
	var hook_dir = global_position.direction_to(hook_pos)
	var hook_dist = global_position.distance_to(hook_pos)
	
	var displacement = hook_dist - rest_length
	
	var force = Vector2.ZERO
	
	var mass_ratio: float = 1
	
	if hooked_body:
		mass_ratio = mass / hooked_body.mass
		hooked_body.linear_velocity 
	
	if displacement > 0:
		var spring_force_magnitude = stiffness * displacement
		var spring_force = hook_dir * spring_force_magnitude
		
		var vel_dot = velocity.dot(hook_dir)
		var damping = -damping * vel_dot * hook_dir
		
		force = spring_force + damping
		
		velocity += force * mass_ratio * delta
	
	
	#var tug = global_position.distance_to(hook_pos) * 0.02
	#velocity += hook_dir * HOOK_SPEED * tug
	##most barebones dampening: lowers velocity by 0.5% every tick
	print(velocity)
	#velocity *= 0.995 
