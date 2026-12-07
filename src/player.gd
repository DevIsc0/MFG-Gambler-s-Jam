extends CharacterBody2D

var mouse_dir: Vector2

func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("grab"):
		mouse_dir = position.direction_to(get_local_mouse_position())
		grab()

func grab():
	print(mouse_dir)
