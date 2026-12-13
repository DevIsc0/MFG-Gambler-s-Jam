extends Node

@onready var player = %Player 

func _ready() -> void:
	player.died.connect(game_over)

func _physics_process(delta: float) -> void:
	

func game_over():
	if
