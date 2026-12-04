extends Area2D

@onready var som_fonte = get_parent()

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Player":
		if not som_fonte.playing:
			som_fonte.play()

func _on_body_exited(body):
	if body.name == "Player":
		som_fonte.stop()
