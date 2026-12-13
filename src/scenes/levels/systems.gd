extends Node

@onready var player = %Player 
@onready var x_path = %"x-path" as PathFollow2D
@onready var entities = %EntityRoot

var ball_scene = preload("res://src/scenes/entities/ball.tscn")
var bad_ball_scene = preload("res://src/scenes/entities/bad_ball.tscn")
var started = false

var past_first_crank: bool = false

func _ready() -> void:
	player.died.connect(game_over)
	%World.process_mode = Node.PROCESS_MODE_DISABLED
	for pool in %Pools.get_children():
		pool.ball_landed.connect(pool_triggered)
	%crank.cranked.connect(cranked)



func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("right") or Input.is_action_just_pressed("grab"):
		if started == false:
			game_start()
			started = true
	if started:
		if entities.get_child_count() <= 0:
			game_over()
		

func game_start():
	%World.process_mode = Node.PROCESS_MODE_ALWAYS
	%UI.hide()
	var ball = ball_scene.instantiate()
	x_path.progress_ratio = randf()
	ball.global_position = x_path.global_position
	entities.add_child(ball)

func game_over():
	print("game over")
	get_tree().reload_current_scene()

func pool_triggered(body: Node2D):
	x_path.progress_ratio = randf()
	if body.has_meta("bad"):
		var bad_ball = bad_ball_scene.instantiate()
		bad_ball.global_position = x_path.global_position
		entities.add_child(bad_ball)
	else:
		var ball = ball_scene.instantiate()
		ball.global_position = x_path.global_position
		entities.add_child(ball)
		
	var body_pos_x = body.global_position.x
	
	if body_pos_x >= 200 and body_pos_x <= 320:
		var bad_ball = bad_ball_scene.instantiate()
		bad_ball.global_position = x_path.global_position
		entities.add_child(bad_ball)
		
	if body_pos_x >= -338 and body_pos_x <= -212:
		var ball = ball_scene.instantiate()
		ball.global_position = x_path.global_position
		entities.add_child(ball)
		
	if body_pos_x >= -70 and body_pos_x <= 55:
		if not body.has_meta("bad"):
			game_over()
	
	if past_first_crank:
		%Label4.visible = true
		%Label5.visible = true
		
		if body_pos_x >= -610 and body_pos_x <= -480:
			entities.get_children().pick_random().queue_free()
		
		if body_pos_x >= 468 and body_pos_x <= 592:
			entities.get_children().pick_random().queue_free()

func cranked():
	var bad_ball = bad_ball_scene.instantiate()
	var ball = ball_scene.instantiate()
	x_path.progress_ratio = randf()
	if randf() < 0.5:
		ball.global_position = x_path.global_position
		entities.add_child(ball)
	else:
		bad_ball.global_position = x_path.global_position
		entities.add_child(bad_ball)
	past_first_crank = true
