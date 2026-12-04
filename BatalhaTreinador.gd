
extends Area2D

var batalha_iniciada = false

func _ready():
	body_entered.connect(_on_body_entered)
	print("ÁREA DE BATALHA ATIVADA: ", get_parent().name)

func _on_body_entered(body):
	if GameData.treinadores_derrotados.has(get_parent().name):
		return
	
	print("ALGO/ALGUÉM ENTROU NA ÁREA: ", body.name)

	if body.name != "Player":
		return

	if batalha_iniciada:
		return

	batalha_iniciada = true

	var mapa = get_tree().current_scene.scene_file_path
	var cena_batalha = ""

	match mapa:
		"res://map01.tscn":
			cena_batalha = "res://battle01.tscn"

		"res://map02.tscn":
			cena_batalha = "res://battle02.tscn"

		"res://map03.tscn":
			cena_batalha = "res://battle04.tscn"

		"res://map04.tscn":
			cena_batalha = "res://battle05.tscn"

	if cena_batalha == "":
		batalha_iniciada = false
		return

	# Identifica o personagem desafiado
	var treinador = get_parent().name

	if treinador in [
		"AnneCamponesa",
		"KragorCaverna",
		"ElizabethCasteloPrincesa",
		"MordrakMasmorra"
	]:
		if not GameData.pode_enfrentar_lider(treinador):
			print("Derrote todos os treinadores necessários primeiro!")
			batalha_iniciada = false
			return

	get_tree().set_meta("tipo_batalha", "trainer")
	get_tree().set_meta("treinador_inimigo", treinador)
	get_tree().set_meta("mapa_origem_batalha", mapa)

	print("Treinador desafiado: ", treinador)
	print("Cena de batalha: ", cena_batalha)
	print("Mapa de origem: ", mapa)

	get_tree().call_deferred(
		"change_scene_to_file",
		cena_batalha
	)
