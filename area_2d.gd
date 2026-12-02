extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player":
		if not GameData.pode_entrar_mapa("res://map02.tscn"):
			print("Derrote todos os moradores da vila e Anne primeiro!")
			return
		GameData.entrando_caverna = true

		get_tree().call_deferred(
			"change_scene_to_file",
			"res://map02.tscn"
		)
		GameData.entrando_caverna = true
	# get_tree().call_deferred("change_scene_to_file", "res://map02.tscn")
