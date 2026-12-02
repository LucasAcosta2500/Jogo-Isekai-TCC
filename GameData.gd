extends Node

var posicao_jogador: Vector2 = Vector2.ZERO
var mapa_atual: String = "res://map01.tscn"
var possui_posicao_salva: bool = false
var entrando_caverna: bool = false

var historia_concluida: bool = false

var treinadores_derrotados: Array[String] = []

var maca: int = 0
var ameixa: int = 0
var limao: int = 0

var estoque_arvores: Dictionary = {}

var dinheiro: int = 100

var pocao: int = 0
var super_pocao: int = 0
var reviver: int = 0
var restaurador: int = 0
var batata_cozida: int = 0
var tomate: int = 0

func _ready():
	preparar_estoque_loja()

func registrar_vitoria_treinador(nome: String):
	if not treinadores_derrotados.has(nome):
		treinadores_derrotados.append(nome)

	if nome == "MordrakMasmorra":
		historia_concluida = true
		print("HISTÓRIA CONCLUÍDA!")


func todos_derrotados(lista: Array) -> bool:
	for treinador in lista:
		if not treinadores_derrotados.has(treinador):
			return false

	return true
	
const TREINADORES_VILA = [
	"CamponêsMorador1",
	"CamponêsMorador2",
	"CamponesaMoradora1",
	"CamponesaMoradora2",
	"CamponesaMoradora3"
]

const TREINADORES_CAVERNA = [
	"CavernaMorador1",
	"CavernaMorador2",
	"CavernaMorador3",
	"CavernaMoradora1",
	"CavernaMoradora2",
	"CavernaMoradora3"
]

const TREINADORES_CASTELO = [
	"CavaleiraCastelo1",
	"CavaleiraCastelo2",
	"CavaleiroCastelo1",
	"CavaleiroCastelo2",
	"ArqueiraCastelo1",
	"ArqueiraCastelo2",
	"ArqueiroCastelo1",
	"ArqueiroCastelo2"
]

const TREINADORES_MASMORRA = [
	"PrisioneiraMasmorra1",
	"PrisioneiraMasmorra2",
	"PrisioneiraMasmorra3",
	"PrisioneiroMasmorra1",
	"PrisioneiroMasmorra2",
	"PrisioneiroMasmorra3"
]

const LIMITE_FRUTAS_ARVORE = 15
const TEMPO_REPOSICAO_FRUTA = 180.0 # 3 minutos

const ESTOQUE_MAXIMO_LOJA = 5
const LIMITE_REPOSICAO_LOJA = 2
const TEMPO_REPOSICAO_LOJA = 300.0 # 5 minutos

var estoque_lojas: Dictionary = {}

var itens_loja = [
	"pocao",
	"super_pocao",
	"batata_cozida",
	"tomate",
	"restaurador",
	"reviver"
]

func pode_enfrentar_lider(nome: String) -> bool:

	if historia_concluida:
		return true

	match nome:
		"AnneCamponesa":
			return todos_derrotados(TREINADORES_VILA)

		"KragorCaverna":
			return todos_derrotados(TREINADORES_CAVERNA)

		"ElizabethCasteloPrincesa":
			return todos_derrotados(TREINADORES_CASTELO)

		"MordrakMasmorra":
			return todos_derrotados(TREINADORES_MASMORRA)

	return true
	
func pode_entrar_mapa(caminho: String) -> bool:

	# Após concluir a história, todos os mapas ficam liberados
	if historia_concluida:
		return true

	match caminho:

		"res://map01.tscn":
			return true

		"res://map02.tscn":
			return todos_derrotados(
				TREINADORES_VILA + ["AnneCamponesa"]
			)

		"res://map03.tscn":
			return todos_derrotados(
				TREINADORES_CAVERNA + ["KragorCaverna"]
			)

		"res://map04.tscn":
			return todos_derrotados(
				TREINADORES_CASTELO + ["ElizabethCasteloPrincesa"]
			)

	return false

func adicionar_fruta(tipo: String):
	match tipo:
		"maca":
			maca += 1
		"ameixa":
			ameixa += 1
		"limao":
			limao += 1
			
func preparar_arvore(id: String):
	if not estoque_arvores.has(id):
		estoque_arvores[id] = {
			"quantidade": LIMITE_FRUTAS_ARVORE,
			"ultima_reposicao": Time.get_unix_time_from_system()
		}

	atualizar_estoque_arvore(id)


func atualizar_estoque_arvore(id: String):
	if not estoque_arvores.has(id):
		return

	var arvore = estoque_arvores[id]
	var agora = Time.get_unix_time_from_system()

	if arvore["quantidade"] >= LIMITE_FRUTAS_ARVORE:
		arvore["ultima_reposicao"] = agora
		return

	var tempo_passado = agora - arvore["ultima_reposicao"]
	var frutas_repostas = int(tempo_passado / TEMPO_REPOSICAO_FRUTA)

	if frutas_repostas > 0:
		arvore["quantidade"] = min(
			arvore["quantidade"] + frutas_repostas,
			LIMITE_FRUTAS_ARVORE
		)

		arvore["ultima_reposicao"] += (
			frutas_repostas * TEMPO_REPOSICAO_FRUTA
		)

	if arvore["quantidade"] >= LIMITE_FRUTAS_ARVORE:
		arvore["ultima_reposicao"] = agora


func colher_fruta_arvore(id: String, tipo: String) -> bool:
	preparar_arvore(id)

	atualizar_estoque_arvore(id)

	var arvore = estoque_arvores[id]

	if arvore["quantidade"] <= 0:
		return false

	arvore["quantidade"] -= 1

	adicionar_fruta(tipo)

	return true
	
func comprar_item(item: String, preco: int) -> bool:
	if dinheiro < preco:
		print("Dinheiro insuficiente!")
		return false

	dinheiro -= preco

	match item:
		"pocao":
			pocao += 1
		"super_pocao":
			super_pocao += 1
		"reviver":
			reviver += 1
		"restaurador":
			restaurador += 1
		"batata_cozida":
			batata_cozida += 1
		"tomate":
			tomate += 1
		_:
			dinheiro += preco
			return false

	print("Compra realizada! Dinheiro restante: $", dinheiro)
	return true


func adicionar_dinheiro(valor: int):
	dinheiro += valor
	print("Você recebeu $", valor)
	print("Dinheiro total: $", dinheiro)


func recompensar_treinador(nome: String):
	if nome in [
		"AnneCamponesa",
		"KragorCaverna",
		"ElizabethCasteloPrincesa",
		"MordrakMasmorra"
	]:
		adicionar_dinheiro(40)
	else:
		adicionar_dinheiro(15)
		

func preparar_estoque_loja():
	for item in itens_loja:
		if not estoque_lojas.has(item):
			estoque_lojas[item] = {
				"quantidade": ESTOQUE_MAXIMO_LOJA,
				"inicio_reposicao": 0.0
			}

		atualizar_estoque_loja(item)

func atualizar_estoque_loja(item: String):
	if not estoque_lojas.has(item):
		return

	var estoque = estoque_lojas[item]

	if estoque["quantidade"] > LIMITE_REPOSICAO_LOJA:
		estoque["inicio_reposicao"] = 0.0
		return

	if estoque["inicio_reposicao"] == 0.0:
		estoque["inicio_reposicao"] = Time.get_unix_time_from_system()
		return

	var agora = Time.get_unix_time_from_system()

	if agora - estoque["inicio_reposicao"] >= TEMPO_REPOSICAO_LOJA:
		estoque["quantidade"] = ESTOQUE_MAXIMO_LOJA
		estoque["inicio_reposicao"] = 0.0


func comprar_item_loja(item: String, preco: int) -> bool:
	preparar_estoque_loja()
	atualizar_estoque_loja(item)

	if not estoque_lojas.has(item):
		return false

	var estoque = estoque_lojas[item]

	if estoque["quantidade"] <= 0:
		print("Item esgotado!")
		return false

	if dinheiro < preco:
		print("Dinheiro insuficiente!")
		return false

	if not comprar_item(item, preco):
		return false

	estoque["quantidade"] -= 1

	if estoque["quantidade"] <= LIMITE_REPOSICAO_LOJA:
		estoque["inicio_reposicao"] = Time.get_unix_time_from_system()

	return true
	
func _input(event):
	if event is InputEventKey and event.pressed:
		print("GAMEDATA RECEBEU: ", event.as_text())
