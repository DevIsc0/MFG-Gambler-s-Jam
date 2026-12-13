extends CharacterBody2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var mouse_dir: Vector2
var mouse_pos: Vector2
var mass: float = 1

signal died()

@export var hook_range: float = 350.0
@export var rest_length = 5.0
@export var stiffness = 1.7
@export var damping = 1.5

var active_limbs: int

var hook_point_preload = preload("res://src/scenes/entities/hook_point.tscn")

@onready var raycast = %RayCast2D as RayCast2D
@onready var limb_controller = %LimbController as Marker2D
@onready var line2d = %Line2D as Line2D

const PUSH_FORCE = 15.0
const MIN_PUSH_FORCE = 10.0
var SPEED = 300.0

func _physics_process(delta: float) -> void:
	
	push()
	
	var line = line2d.points
	line[1] = get_global_mouse_position()
	
	mouse_pos = get_global_mouse_position() - global_position
	mouse_dir = position.direction_to(get_global_mouse_position())
	raycast.target_position = hook_range * mouse_dir
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if Input.is_action_just_pressed("right"):
		for child in limb_controller.get_children():
			child.queue_free()
	
	%OctopusEyes.offset = lerp(%OctopusEyes.position, velocity.normalized()*1.5, 0.5)
	
	active_limbs = limb_controller.get_child_count()
	
	if Input.is_action_just_pressed("grab") and active_limbs <= 10:
		#print(active_limbs)
		reach()
	
	apply_hook_forces(delta)
	move_and_slide()



func reach():
	var hook_point_scene = hook_point_preload.instantiate() as Marker2D
	var collision_point: Vector2
	
	if raycast.is_colliding():
		collision_point = raycast.get_collision_point()
		#print(collision_point.distance_to(global_position))
		
		if collision_point.distance_to(global_position) <= hook_range:
			#print(collision_point)
			hook_point_scene.global_position = collision_point
			limb_controller.add_child(hook_point_scene)
			%grab_audio.pitch_scale = clamp(randf() * 2, 0.8, 1.2)
			%grab_audio.play()



func apply_hook_forces(delta):
	var hook_pos: Vector2
	var hooked_body: Object
	
	for active_hook_point in limb_controller.get_children():
		#checks if hook_point is active
		if active_hook_point.is_visible and active_hook_point is HookPoint:
			if raycast.get_collider() == RigidBody2D:
				hooked_body = raycast.get_collider()
			hook_pos = active_hook_point.global_position
			var line_node = active_hook_point.get_child(0) as Line2D
			var line = line_node.points
			line[1] = limb_controller.global_position - line_node.global_position
			line_node.points = line
			#print(line)
			hook_force(hook_pos, hooked_body, delta)

@warning_ignore("unused_parameter") #scrapped pull rigidbody, but kept just in case
func hook_force(hook_pos: Vector2, hooked_body: RigidBody2D, delta):
	active_limbs = limb_controller.get_child_count()
	
	var hook_dir = global_position.direction_to(hook_pos)
	var hook_dist = global_position.distance_to(hook_pos)
	
	var displacement = hook_dist - rest_length
	
	var force = Vector2.ZERO
	
	if displacement > 0:
		
		var spring_force_magnitude = stiffness * active_limbs/2 * displacement
		var spring_force = hook_dir * spring_force_magnitude
		
		var vel_dot = velocity.dot(hook_dir)
		var damping = -damping * vel_dot * hook_dir
		
		
		force = (spring_force + damping)
		
		velocity += force * delta
	
	#https://youtu.be/niggxMUm0fk?si=in0BwPhKkRmWfZiR spring force code

func push(): #from https://www.youtube.com/watch?v=8fzM3z22fvE
	for i in get_slide_collision_count():
		var c = get_slide_collision(i)
		if c.get_collider() is RigidBody2D:
			var push_force = (PUSH_FORCE * velocity.length() / SPEED) + MIN_PUSH_FORCE
			c.get_collider().apply_central_impulse(-c.get_normal() * push_force)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	print("died")
	died.emit()
