extends Area2D

@onready var som_lago = $AudioStreamPlayer

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Player":
		if not som_lago.playing:
			som_lago.play()

func _on_body_exited(body):
	if body.name == "Player":
		som_lago.stop()
