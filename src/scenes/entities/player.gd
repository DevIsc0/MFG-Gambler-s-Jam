extends CharacterBody2D

const LIMBS: int = 11
var current_limb: int = 0
var mouse_dir: Vector2
var mouse_pos: Vector2

const HOOK_RANGE: float = 200.0

var hook_point_preload = preload("res://src/scenes/entities/hook_point.tscn")

@onready var raycast = %RayCast2D as RayCast2D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity()
	
	mouse_pos = get_global_mouse_position() - global_position
	mouse_dir = position.direction_to(get_global_mouse_position())
	raycast.target_position = mouse_pos
	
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
			print(collision_point)
			hook_point_scene.global_position = collision_point
			add_child(hook_point_scene)
