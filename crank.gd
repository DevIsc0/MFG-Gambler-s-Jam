extends Sprite2D

signal cranked()

@onready var crank = %Crank

var crank_num: int

func _physics_process(delta: float) -> void:
	%Label.text = str(crank_num)
	if crank_num >= 11:
		crank_num = 0
		crank.rotation_degrees = -70.0 
		cranked.emit()

func crank_up():
	crank_num += 1
	crank.rotate(0.4)
	if crank_num < 11:
		%crank_audio.pitch_scale = clamp(randf() * 2, 0.8, 1.2)
		%crank_audio.play()
	else:
		%crank_end_audio.pitch_scale = clamp(randf() * 2, 0.8, 1.2)
		%crank_end_audio.play()
