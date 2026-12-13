extends Area2D

signal ball_landed(x_pos: float)

func _on_body_entered(body: Node2D) -> void:
	ball_landed.emit(body)
	body.queue_free()
	%crank.crank_up()
