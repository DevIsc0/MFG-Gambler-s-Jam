extends CharacterBody2D

var limbs = [false, false, false, false, false, false, false, false, false, false, false]
var current_limb: int = 0
var mouse_dir: Vector2
var mouse_pos: Vector2

var hook_point = preload("res://src/scenes/entities/hook_point.tscn")
var add_hook_point = hook_point.instantiate()

@onready var raycast = %RayCast2D as RayCast2D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity()
	
	mouse_pos = get_global_mouse_position() - position
	mouse_dir = position.direction_to(get_global_mouse_position())
	raycast.target_position = mouse_pos
	
	if Input.is_action_just_pressed("grab"):
		var collision_point: Vector2
		if raycast.is_colliding():
			collision_point = raycast.get_collision_point()
			print(collision_point)
			add_child(add_hook_point)
			add_hook_point.global_position = collision_point
		#grab()
	
	move_and_slide()

#func grab():
		
