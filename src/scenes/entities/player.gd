extends CharacterBody2D

const LIMBS: int = 11
const HOOK_RANGE: float = 220.0
const HOOK_SPEED: Vector2 = Vector2(0.5, 0.5)

var current_limb: int = 0
var mouse_dir: Vector2
var mouse_pos: Vector2


var hook_point_preload = preload("res://src/scenes/entities/hook_point.tscn")

@onready var raycast = %RayCast2D as RayCast2D
@onready var limb_point = %LimbPoint as Marker2D


func _physics_process(delta: float) -> void:
	
	mouse_pos = get_global_mouse_position() - global_position
	mouse_dir = position.direction_to(get_global_mouse_position())
	raycast.target_position = mouse_pos
	
	apply_hook_forces()
	
	if Input.is_action_just_pressed("grab"):
		reach()
	#for hook_point in find_children("?", "hook_point"):
		#hook_point as Marker2D
		#hook_point.global_position
	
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
			limb_point.add_child(hook_point_scene)

func apply_hook_forces():
	var hook_pos: Vector2
	for active_hook_point in limb_point.get_children():
		if active_hook_point.is_visible and active_hook_point is HookPoint:
			hook_pos = active_hook_point.global_position
			hook_force(hook_pos)

func hook_force(hook_pos: Vector2):
	var tug = global_position.distance_to(hook_pos) * 0.02
	velocity += global_position.direction_to(hook_pos) * HOOK_SPEED * tug
	#most barebones dampening: lowers velocity by 0.5% every tick
	print(velocity)
	velocity *= 0.995 
