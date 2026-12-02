
extends Area2D

@export_enum("maca", "ameixa", "limao")
var tipo_fruta: String = "maca"

@export var id_arvore: String = "ArvoreMaca1"

var jogador_perto = false
var pergunta: ConfirmationDialog


func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	GameData.preparar_arvore(id_arvore)

	pergunta = ConfirmationDialog.new()
	pergunta.title = "Coletar fruta"
	pergunta.get_ok_button().text = "Sim"
	pergunta.get_cancel_button().text = "Não"

	get_tree().root.add_child.call_deferred(pergunta)

	pergunta.confirmed.connect(_on_confirmed)


func _on_body_entered(body):
	if body.name != "Player":
		return

	jogador_perto = true

	GameData.atualizar_estoque_arvore(id_arvore)

	var quantidade = GameData.estoque_arvores[id_arvore]["quantidade"]

	if quantidade > 0:
		pergunta.dialog_text = "Deseja colher esta fruta?"
	else:
		pergunta.dialog_text = "Esta árvore está sem frutas. Aguarde a reposição."

	pergunta.popup_centered()


func _on_body_exited(body):
	if body.name == "Player":
		jogador_perto = false
		pergunta.hide()


func _on_confirmed():
	if not jogador_perto:
		return

	if GameData.colher_fruta_arvore(id_arvore, tipo_fruta):
		print("Fruta coletada! Estoque restante: ",
			GameData.estoque_arvores[id_arvore]["quantidade"])
	else:
		print("Esta árvore está sem frutas!")
