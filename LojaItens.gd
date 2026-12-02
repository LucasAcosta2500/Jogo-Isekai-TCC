
extends Area2D

@export_enum("pocoes", "alimentos")
var tipo_loja: String = "pocoes"

var jogador_perto = false
var camada: CanvasLayer
var painel: PanelContainer
var lista: VBoxContainer
var dinheiro_label: Label
var mensagem_label: Label


func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	GameData.preparar_estoque_loja()

	criar_loja()


func criar_loja():
	camada = CanvasLayer.new()
	add_child(camada)

	painel = PanelContainer.new()
	painel.position = Vector2(400, 150)
	painel.custom_minimum_size = Vector2(320, 350)
	camada.add_child(painel)

	lista = VBoxContainer.new()
	painel.add_child(lista)

	painel.visible = false


func _on_body_entered(body):
	if body.name != "Player":
		return

	jogador_perto = true
	atualizar_loja()
	painel.visible = true


func _on_body_exited(body):
	if body.name == "Player":
		jogador_perto = false
		painel.visible = false


func atualizar_loja():
	for filho in lista.get_children():
		filho.queue_free()

	var titulo = Label.new()
	titulo.text = "LOJA DE ITENS"
	lista.add_child(titulo)

	dinheiro_label = Label.new()
	dinheiro_label.text = "Dinheiro: $" + str(GameData.dinheiro)
	lista.add_child(dinheiro_label)

	mensagem_label = Label.new()
	lista.add_child(mensagem_label)

	if tipo_loja == "pocoes":
		criar_botao("Poção", "pocao", 20)
		criar_botao("Super Poção", "super_pocao", 40)

	elif tipo_loja == "alimentos":
		criar_botao("Batata cozida", "batata_cozida", 35)
		criar_botao("Tomate", "tomate", 10)
		criar_botao("Restaurador", "restaurador", 50)
		criar_botao("Reviver", "reviver", 60)

	var fechar = Button.new()
	fechar.text = "Fechar loja"
	fechar.pressed.connect(fechar_loja)
	lista.add_child(fechar)


func criar_botao(nome: String, item: String, preco: int):
	GameData.atualizar_estoque_loja(item)

	var quantidade = GameData.estoque_lojas[item]["quantidade"]

	var botao = Button.new()

	botao.text = (
		nome + " - $" + str(preco) +
		" (" + str(quantidade) + " disponíveis)"
	)

	botao.disabled = quantidade <= 0 or GameData.dinheiro < preco

	if quantidade <= 0:
		botao.text = nome + " - ESGOTADO"

	botao.pressed.connect(comprar.bind(item, preco))

	lista.add_child(botao)


func comprar(item: String, preco: int):
	if not jogador_perto:
		return

	if GameData.comprar_item_loja(item, preco):
		mensagem_label.text = "Compra realizada!"
	else:
		if GameData.dinheiro < preco:
			mensagem_label.text = "Dinheiro insuficiente!"
		else:
			mensagem_label.text = "Item esgotado!"

	atualizar_loja()


func fechar_loja():
	painel.visible = false
