extends Node

# =====================================================
# REFERÊNCIAS DA CENA
# =====================================================

@onready var player = $"../Player"
@onready var wild_creature = $"../WildCreature"

@onready var player_sprite = $"../Player/CharacterSprite"
@onready var creature_sprite = $"../WildCreature/CreatureSprite"
@onready var player_creature_sprite = $"../Player/CharacterSprite"

@onready var camera = $"../Camera2D"

@onready var dialogue = $"../UI/DialogueBox/DialogueText"

@onready var player_hp_bar = $"../UI/PlayerHP"
@onready var allied_hp_bar = $"../UI/PlayerHP2"
@onready var enemy_hp_bar = $"../UI/EnemyHP"
@onready var enemy_trainer_hp_bar = $"../UI/EnemyHP2"

@onready var attack_button = $"../UI/Atacar"

@onready var creatures_button = $"../UI/Criaturas"

@onready var bag_button = $"../UI/Bolsa"

@onready var run_button = $"../UI/Fugir"

@onready var ui = $"../UI"

@onready var player_character: AnimatedSprite2D = $"../Player/CharacterSprite"
@onready var enemy_character: AnimatedSprite2D = $"../WildCreature/CreatureSprite"
@onready var allied_character: AnimatedSprite2D = $"../AlliedCreature/CreatureSprite"
@onready var trainer_character: AnimatedSprite2D = $"../CreatureTrainer/AnimatedSprite2D"

# =====================================================
# DADOS DA BATALHA
# =====================================================

var battle_finished = false
var current_turn = "player"

var battle_type = "wild"
var ambiente_batalha = "gramado"

# =====================================================
# NÍVEIS DE DIFICULDADE POR REGIÃO
# =====================================================

var nivel_minimo_regiao = 1
var nivel_maximo_regiao = 3

var nivel_treinador_inimigo = 1
var nivel_criatura_inimiga = 1

var primeira_batalha = true

var golpe_terra = SkillData.new()

var golpe_planta = SkillData.new()

var golpe_fogo = SkillData.new()

var golpe_agua = SkillData.new()

var golpe_gelo = SkillData.new()

var turno = 1

var clima = "Normal"

var terreno = "Normal"

# =====================================================
# DADOS DO JOGADOR
# =====================================================

var player_hp = 100
var player_max_hp = 100

var player_attack = 20
var player_defense = 10
var player_special = 15

# DADOS DO TREINADOR INIMIGO

var enemy_trainer_hp = 100
var enemy_trainer_max_hp = 100

# ==========================
# BOLSA
# ==========================

var bolsa_panel: PanelContainer
var bolsa_lista: VBoxContainer

var pocao = 0
var super_pocao = 0
var reviver = 0
var restaurador = 0

var maca = 0
var limao = 0
var ameixa = 0
var batata_cozida = 0
var tomate = 0

var item_em_uso = ""

# =====================================================
# COLEÇÃO DE CREATURES
# =====================================================

var player_has_creature = false

var creatures : Array[CreatureData] = []

var creature_ativa = -1

var criatura_selvagem : CreatureData

var creatures_panel: PanelContainer
var creatures_lista: VBoxContainer

# =====================================================
# ESPÉCIES
# =====================================================
var criatura_terra = CreatureData.new()
var criatura_planta = CreatureData.new()
var criatura_fogo = CreatureData.new()
var criatura_agua = CreatureData.new()
var criatura_gelo = CreatureData.new()
var criatura_treinador: CreatureData

func obter_criatura_inimiga() -> CreatureData:

	if battle_type == "trainer":
		return criatura_treinador

	return criatura_selvagem

func _ready():

	# Botão ATACAR
	if not attack_button.pressed.is_connected(_on_atacar_pressed):
		attack_button.pressed.connect(_on_atacar_pressed)

	# Botão CRIATURAS
	if not creatures_button.pressed.is_connected(_on_creatures_pressed):
		creatures_button.pressed.connect(_on_creatures_pressed)

	# Botão BOLSA
	if not bag_button.pressed.is_connected(_on_bolsa_pressed):
		bag_button.pressed.connect(_on_bolsa_pressed)

	# Botão FUGIR
	if not run_button.pressed.is_connected(_on_fugir_pressed):
		run_button.pressed.connect(_on_fugir_pressed)

	allied_character.visible = false

	camera.enabled = true
	camera.make_current()

	configurar_interface()
	criar_interface_bolsa()

	configurar_creatures()

	battle_type = get_tree().get_meta("tipo_batalha", "wild")
	ambiente_batalha = get_tree().get_meta("ambiente_batalha", "gramado")

	configurar_niveis_regiao()

	posicionar_personagens()

	iniciar_batalha()

	atualizar_interface()

	criar_interface_creatures()

	maca = GameData.maca
	ameixa = GameData.ameixa
	limao = GameData.limao
	pocao = GameData.pocao
	super_pocao = GameData.super_pocao
	reviver = GameData.reviver
	restaurador = GameData.restaurador
	batata_cozida = GameData.batata_cozida
	tomate = GameData.tomate

func configurar_interface():

	$"../UI/DialogueBox".visible = true

	$"../UI/PlayerHP".visible = true

	$"../UI/EnemyHP".visible = true

	$"../UI/Atacar".visible = true

	$"../UI/Atacar".disabled = false
	
func posicionar_personagens():

	# Jogador
	player.position = Vector2(-324, 117)

	# Criatura inimiga
	wild_creature.position = Vector2(115, 140)

	# Criatura aliada
	$"../AlliedCreature".position = Vector2(-159, 138)

	# Treinador inimigo
	$"../CreatureTrainer".position = Vector2(290, 122)
	

	# Direção dos personagens
	player_sprite.flip_h = false
	creature_sprite.flip_h = true
	
func configurar_creatures():

	# =====================================
	# CRIATURA DE TERRA
	# =====================================

	criatura_terra.nome = "Criatura de Terra"
	criatura_terra.elemento = "Terra"

	criatura_terra.hp_max = 130
	criatura_terra.hp = 130

	criatura_terra.ataque = 18
	criatura_terra.defesa = 20
	criatura_terra.especial = 10

	# =====================================
	# CRIATURA DE PLANTA
	# =====================================

	criatura_planta.nome = "Criatura de Planta"
	criatura_planta.elemento = "Planta"

	criatura_planta.hp_max = 110
	criatura_planta.hp = 110

	criatura_planta.ataque = 16
	criatura_planta.defesa = 14
	criatura_planta.especial = 18

	# =====================================
	# CRIATURA DE FOGO
	# =====================================

	criatura_fogo.nome = "Criatura de Fogo"
	criatura_fogo.elemento = "Fogo"

	criatura_fogo.hp_max = 100
	criatura_fogo.hp = 100

	criatura_fogo.ataque = 24
	criatura_fogo.defesa = 10
	criatura_fogo.especial = 20

	# =====================================
	# CRIATURA DE ÁGUA
	# =====================================

	criatura_agua.nome = "Criatura de Água"
	criatura_agua.elemento = "Água"

	criatura_agua.hp_max = 120
	criatura_agua.hp = 120

	criatura_agua.ataque = 18
	criatura_agua.defesa = 16
	criatura_agua.especial = 16

	# =====================================
	# CRIATURA DE GELO
	# =====================================

	criatura_gelo.nome = "Criatura de Gelo"
	criatura_gelo.elemento = "Gelo"

	criatura_gelo.hp_max = 115
	criatura_gelo.hp = 115

	criatura_gelo.ataque = 19
	criatura_gelo.defesa = 15
	criatura_gelo.especial = 22
	
func configurar_niveis_regiao():

	var mapa = get_tree().get_meta(
		"mapa_origem_batalha",
		GameData.mapa_atual
	)

	var nome_treinador = get_tree().get_meta(
		"treinador_inimigo",
		""
	)

	# =====================================
	# BATALHAS SELVAGENS
	# =====================================

	if battle_type == "wild":

		match mapa:
			"res://map01.tscn":
				nivel_criatura_inimiga = 1

			"res://map02.tscn":
				nivel_criatura_inimiga = randi_range(4, 5)

			"res://map03.tscn":
				nivel_criatura_inimiga = randi_range(5, 7)

			"res://map04.tscn":
				nivel_criatura_inimiga = randi_range(7, 10)

		print("NÍVEL DA CRIATURA SELVAGEM: ", nivel_criatura_inimiga)
		return

	# =====================================
	# VILA
	# =====================================

	if mapa == "res://map01.tscn":

		if nome_treinador == "AnneCamponesa":
			nivel_treinador_inimigo = 3
		else:
			nivel_treinador_inimigo = 2

	# =====================================
	# CAVERNA
	# =====================================

	elif mapa == "res://map02.tscn":

		if nome_treinador == "KragorCaverna":
			nivel_treinador_inimigo = 5
		else:
			nivel_treinador_inimigo = 4

	# =====================================
	# CASTELO
	# =====================================

	elif mapa == "res://map03.tscn":

		if nome_treinador == "ElizabethCasteloPrincesa":
			nivel_treinador_inimigo = 7

		elif nome_treinador.contains("Arqueir"):
			nivel_treinador_inimigo = 5

		elif nome_treinador.contains("Cavaleir"):
			nivel_treinador_inimigo = 6

	# =====================================
	# MASMORRA
	# =====================================

	elif mapa == "res://map04.tscn":

		if nome_treinador == "MordrakMasmorra":
			nivel_treinador_inimigo = 10
		else:
			nivel_treinador_inimigo = randi_range(7, 9)

	# A criatura terá o mesmo nível do treinador
	nivel_criatura_inimiga = nivel_treinador_inimigo

	print("REGIÃO: ", mapa)
	print("TREINADOR: ", nome_treinador)
	print("NÍVEL DO TREINADOR: ", nivel_treinador_inimigo)
	print("NÍVEL DA CRIATURA INIMIGA: ", nivel_criatura_inimiga)
func aplicar_nivel_criatura(criatura: CreatureData):

	var diferenca = criatura.nivel - 5

	criatura.hp_max = max(1, criatura.hp_max + diferenca * 10)
	criatura.ataque = max(1, criatura.ataque + diferenca * 3)
	criatura.defesa = max(1, criatura.defesa + diferenca * 2)
	criatura.especial = max(1, criatura.especial + diferenca * 2)
	criatura.velocidade = max(1, criatura.velocidade + diferenca * 2)

	criatura.hp = criatura.hp_max
	
func sortear_criatura_treinador() -> void:

	var mapa = get_tree().get_meta(
		"mapa_origem_batalha",
		GameData.mapa_atual
	)

	var criaturas_disponiveis: Array[CreatureData] = []

	match mapa:

		"res://map01.tscn":
			criaturas_disponiveis = [
				criatura_terra,
				criatura_planta,
				criatura_agua
			]

		"res://map02.tscn":
			criaturas_disponiveis = [
				criatura_gelo,
				criatura_agua,
				criatura_terra
			]

		"res://map03.tscn":
			criaturas_disponiveis = [
				criatura_fogo,
				criatura_agua,
				criatura_planta
			]

		"res://map04.tscn":
			criaturas_disponiveis = [
				criatura_fogo,
				criatura_gelo,
				criatura_terra
			]

	if criaturas_disponiveis.is_empty():
		push_error("Nenhuma criatura configurada para esta região!")
		return

	var indice = randi_range(
		0,
		criaturas_disponiveis.size() - 1
	)

	criatura_treinador = criaturas_disponiveis[indice].duplicate(true)

	criatura_treinador.nivel = nivel_criatura_inimiga

	aplicar_nivel_criatura(criatura_treinador)

	print("CRIATURA DO TREINADOR: ", criatura_treinador.nome)
	print("ELEMENTO: ", criatura_treinador.elemento)
	print("NÍVEL: ", criatura_treinador.nivel)
	
func calcular_multiplicador(atacante:String, defensor:String) -> float:

	if atacante == "Fogo" and defensor == "Planta":
		return 2.0

	if atacante == "Planta" and defensor == "Água":
		return 2.0

	if atacante == "Água" and defensor == "Fogo":
		return 2.0

	if atacante == "Terra" and defensor == "Fogo":
		return 2.0

	if atacante == "Gelo" and defensor == "Planta":
		return 2.0

	# Resistências

	if atacante == "Planta" and defensor == "Fogo":
		return 0.5

	if atacante == "Fogo" and defensor == "Água":
		return 0.5

	if atacante == "Água" and defensor == "Planta":
		return 0.5

	if atacante == "Fogo" and defensor == "Terra":
		return 0.5

	if atacante == "Planta" and defensor == "Gelo":
		return 0.5

	return 1.0
	

func sortear_creature_selvagem():

	ambiente_batalha = get_tree().get_meta("ambiente_batalha", "gramado")

	print("AMBIENTE RECEBIDO: ", ambiente_batalha)

	if ambiente_batalha == "gramado":

		var numero = randi_range(0, 2)

		match numero:
			0:
				criatura_selvagem = criatura_fogo
			1:
				criatura_selvagem = criatura_planta
			2:
				criatura_selvagem = criatura_terra

	elif ambiente_batalha == "praia":

		var numero = randi_range(0, 1)

		match numero:
			0:
				criatura_selvagem = criatura_terra
			1:
				criatura_selvagem = criatura_agua

	elif ambiente_batalha == "caverna":

		var numero = randi_range(0, 2)

		match numero:
			0:
				criatura_selvagem = criatura_terra
			1:
				criatura_selvagem = criatura_gelo
			2:
				criatura_selvagem = criatura_agua

# Cria uma cópia para não alterar a espécie original
	criatura_selvagem = criatura_selvagem.duplicate(true) as CreatureData

# Aplica o nível sorteado
	criatura_selvagem.nivel = nivel_criatura_inimiga

	aplicar_nivel_criatura(criatura_selvagem)

	print("CRIATURA SORTEADA: ", criatura_selvagem.nome)
	print("NÍVEL DA CRIATURA: ", criatura_selvagem.nivel)

func selecionar_criatura_visual(nome_criatura: String):

	match nome_criatura:

		"Criatura de Fogo":
			player_character.play("fogo_idle")

		"Criatura de Água":
			player_character.play("agua_idle")

		"Criatura de Planta":
			player_character.play("planta_idle")

		"Criatura de Gelo":
			player_character.play("gelo_idle")

		"Criatura de Terra":
			player_character.play("terra_idle")
			
func atualizar_visual_criatura_aliada():

	if creatures.is_empty() or creature_ativa < 0:
		allied_character.get_parent().visible = false
		return

	allied_character.get_parent().visible = true

	var nome = creatures[creature_ativa].nome

	selecionar_criatura_visual(nome)
			
func selecionar_sprite_inimigo(nome_criatura: String):
	
	print("Inimigo: ", nome_criatura)

	print("Animações disponíveis: ", enemy_character.sprite_frames.get_animation_names())

	match nome_criatura:

		"Criatura de Fogo":
			enemy_character.play("fogo_idle")

		"Criatura de Água":
			enemy_character.play("agua_idle")

		"Criatura de Planta":
			enemy_character.play("planta_idle")

		"Criatura de Gelo":
			enemy_character.play("gelo_idle")

		"Criatura de Terra":
			enemy_character.play("terra_idle")

func animar_ataque_inimigo():

	var inimigo = obter_criatura_inimiga()

	if inimigo == null:
		return

	var animacao = ""

	match inimigo.elemento:
		"Fogo":
			animacao = "fogo_attack"
		"Água":
			animacao = "agua_attack"
		"Planta":
			animacao = "planta_attack"
		"Gelo":
			animacao = "gelo_attack"
		"Terra":
			animacao = "terra_attack"

	if animacao != "":
		enemy_character.play(animacao)
		await enemy_character.animation_finished

	selecionar_sprite_inimigo(inimigo.nome)

func animar_ataque_jogador():

	player_character.play("Attack")

	await player_character.animation_finished

	player_character.play("Idle")

func tocar_animacao_ataque(sprite: AnimatedSprite2D, nome_criatura: String):
	var animacao = ""

	match nome_criatura:
		"Criatura de Fogo":
			animacao = "fogo_attack"
		"Criatura de Água":
			animacao = "agua_attack"
		"Criatura de Planta":
			animacao = "planta_attack"
		"Criatura de Gelo":
			animacao = "gelo_attack"
		"Criatura de Terra":
			animacao = "terra_attack"

	if animacao != "" and sprite.sprite_frames.has_animation(animacao):
		sprite.play(animacao)
		await sprite.animation_finished
		selecionar_animacao_idle(sprite, nome_criatura)
		
func selecionar_animacao_idle(sprite: AnimatedSprite2D, nome_criatura: String):
	match nome_criatura:
		"Criatura de Fogo":
			sprite.play("fogo_idle")
		"Criatura de Água":
			sprite.play("agua_idle")
		"Criatura de Planta":
			sprite.play("planta_idle")
		"Criatura de Gelo":
			sprite.play("gelo_idle")
		"Criatura de Terra":
			sprite.play("terra_idle")

func mostrar_criatura_aliada(nome_criatura: String):

	allied_character.visible = true

	match nome_criatura:

		"Criatura de Fogo":
			allied_character.play("fogo_idle")

		"Criatura de Água":
			allied_character.play("agua_idle")

		"Criatura de Planta":
			allied_character.play("planta_idle")

		"Criatura de Gelo":
			allied_character.play("gelo_idle")

		"Criatura de Terra":
			allied_character.play("terra_idle")


func iniciar_batalha():

	battle_finished = false

	if primeira_batalha:
		creature_ativa = -1
		player_has_creature = false

	# Sorteia o inimigo conforme o tipo de batalha
	if battle_type == "trainer":

		atualizar_sprite_treinador()
		sortear_criatura_treinador()

		if criatura_treinador == null:
			push_error("Não foi possível selecionar a criatura do treinador!")
			return

		mostrar_texto(
			" " + str(get_tree().get_meta("treinador_inimigo", "Treinador")) +
			" enviou " + criatura_treinador.nome + "!"
		)

	else:

		sortear_creature_selvagem()
		atualizar_sprite_selvagem()

		mostrar_texto("Uma " + criatura_selvagem.nome + " apareceu!")

	# Visibilidade dos personagens
	player_sprite.visible = true
	player_character.play("Idle")

	allied_character.visible = creature_ativa >= 0 and creature_ativa < creatures.size()

	wild_creature.visible = true
	enemy_character.visible = true

	# O treinador só aparece em batalhas contra NPCs
	$"../CreatureTrainer".visible = battle_type == "trainer"

	if battle_type == "trainer":
		selecionar_sprite_inimigo(criatura_treinador.nome)

	atualizar_barras_hp()

	player_turn()
	
func atualizar_sprite_treinador():

	var frames = get_tree().get_meta(
		"sprite_frames_treinador",
		null
	)

	var animacao = get_tree().get_meta(
		"animacao_treinador",
		""
	)

	if frames == null:
		push_warning("Sprite do treinador não foi recebido!")
		return

	trainer_character.sprite_frames = frames

	if animacao != "" and trainer_character.sprite_frames.has_animation(animacao):

		trainer_character.play(animacao)

		# Faz o treinador olhar para a esquerda
		trainer_character.flip_h = true

	else:
		push_warning("Animação do treinador não encontrada: " + animacao)

func mostrar_texto(texto):

	dialogue.text = texto

	print(texto)
	
func jogador_esta_lutando() -> bool:

	if creature_ativa == -1:
		return true

	return false
	
func player_turn():
	
	if !jogador_esta_lutando():
		
		processar_status(creatures[creature_ativa])

	if battle_finished:
		return

	current_turn = "player"
	bloquear_botoes(false)

	if jogador_esta_lutando():
		mostrar_texto("Escolha uma ação para o jogador.")
	else:
		mostrar_texto("Escolha uma ação para " + creatures[creature_ativa].creature_name + ".")

func bloquear_botoes(bloquear: bool):
	attack_button.disabled = bloquear
	creatures_button.disabled = bloquear
	bag_button.disabled = bloquear
	run_button.disabled = bloquear

func atualizar_sprite_selvagem():
	if criatura_selvagem == null:
		return

	selecionar_sprite_inimigo(criatura_selvagem.nome)

func enemy_turn():

	current_turn = "enemy"
	bloquear_botoes(true)

	var inimigo = obter_criatura_inimiga()

	if inimigo == null:
		return

	processar_status(inimigo)

	if battle_finished:
		return

	if inimigo.is_defeated():
		victory()
		return

	await get_tree().create_timer(1.0).timeout

	if battle_finished:
		return

	enemy_attack()


func atacar():

	if battle_finished:
		return

	# Animação do treinador quando ele estiver lutando
	if jogador_esta_lutando():
		await animar_ataque_jogador()

		if battle_finished:
			return

	# Define o ataque inicial
	var damage = player_attack
	var elemento_atacante = "Normal"

	# Se existir uma criatura ativa, utiliza os atributos dela
	if !jogador_esta_lutando():
		damage = creatures[creature_ativa].ataque
		elemento_atacante = creatures[creature_ativa].elemento

		# Animação da criatura aliada
		await tocar_animacao_ataque(
			allied_character,
			creatures[creature_ativa].nome
		)

	# Obtém a criatura inimiga correta
	var inimigo = obter_criatura_inimiga()

	if inimigo == null:
		return

	# Calcula a vantagem elemental
	var multiplicador = calcular_multiplicador(
		elemento_atacante,
		inimigo.elemento
	)

	# Calcula o dano e o crítico
	damage = int(damage * multiplicador)
	damage = int(damage * critico())

	if damage < 1:
		damage = 1

	if multiplicador > 1:
		mostrar_texto("Foi super efetivo!")
	elif multiplicador < 1:
		mostrar_texto("Não foi muito efetivo...")

	# Aplica o dano na criatura inimiga
	inimigo.receive_damage(damage)

	atualizar_barras_hp()

	if jogador_esta_lutando():
		mostrar_texto("Você atacou a criatura inimiga!")
	else:
		mostrar_texto(creatures[creature_ativa].nome + " atacou!")

	# Verifica se o inimigo foi derrotado
	if inimigo.is_defeated():
		victory()
		return

	await get_tree().create_timer(1.0).timeout

	enemy_turn()

func enemy_attack():

	if battle_finished:
		return

	var inimigo = obter_criatura_inimiga()

	if inimigo == null:
		return

	var damage = inimigo.ataque

	await animar_ataque_inimigo()

	if battle_finished:
		return

	if jogador_esta_lutando():

		damage -= player_defense

		if damage < 1:
			damage = 1

		player_hp -= damage
		player_hp = max(player_hp, 0)

		atualizar_barras_hp()

		mostrar_texto("A criatura inimiga atacou você!")

		if player_hp <= 0:
			defeat()
			return

	else:

		damage -= creatures[creature_ativa].defesa

		if damage < 1:
			damage = 1

		creatures[creature_ativa].receive_damage(damage)

		atualizar_barras_hp()

		mostrar_texto(
			"A criatura inimiga atacou " +
			creatures[creature_ativa].nome + "!"
		)

		if creatures[creature_ativa].is_defeated():
			escolher_nova_creature()
			return

	await get_tree().create_timer(1.0).timeout

	var inimigo_atual = obter_criatura_inimiga()

	if inimigo_atual != null:
		selecionar_sprite_inimigo(inimigo_atual.nome)

	player_turn()
	
func trocar_creature(indice):

	if indice < 0:
		return

	if indice >= creatures.size():
		return

	if creatures[indice].is_defeated():
		mostrar_texto("Essa Creature está sem HP!")
		return

	creature_ativa = indice

	# Mostra a criatura aliada
	allied_character.get_parent().visible = true

	# Atualiza a aparência da criatura
	selecionar_criatura_visual(creatures[indice].nome)

	mostrar_texto(creatures[indice].nome + " entrou na batalha!")

	atualizar_interface()

	player_turn()
	
func escolher_nova_creature():

	for i in range(creatures.size()):

		if !creatures[i].is_defeated():

			creature_ativa = i

			mostrar_texto(creatures[i].nome + " entrou na batalha!")

			player_turn()

			return

	# Nenhuma Creature disponível
	creature_ativa = -1

	mostrar_texto("Todas as suas Creatures foram derrotadas!")

	await get_tree().create_timer(1.5).timeout

	player_turn()
	

func victory():

	battle_finished = true

	mostrar_texto("Você venceu!")

	# =====================================
	# VITÓRIA CONTRA TREINADOR
	# =====================================

	if battle_type == "trainer":

		var nome_treinador = get_tree().get_meta(
			"treinador_inimigo",
			""
		)

		GameData.registrar_vitoria_treinador(nome_treinador)

		GameData.recompensar_treinador(nome_treinador)

		print("Treinador derrotado: ", nome_treinador)

		if !jogador_esta_lutando():
			ganhar_experiencia(
				creatures[creature_ativa],
				20
			)

		await get_tree().create_timer(2).timeout

		# Vitória contra Mordrak: finaliza a história
		if nome_treinador == "MordrakMasmorra":
			get_tree().change_scene_to_file("res://map01.tscn")
			return

		# Retorna ao mapa onde a batalha começou
		get_tree().change_scene_to_file(GameData.mapa_atual)
		return

	# =====================================
	# VITÓRIA CONTRA CRIATURA SELVAGEM
	# =====================================

	if battle_type == "wild":

		await get_tree().create_timer(1.5).timeout

		GameData.adicionar_dinheiro(5)

		capturar_creature()

		return

func capturar_creature():

	if criatura_selvagem == null:
		return

	creatures.append(criatura_selvagem)

	player_has_creature = true

	if creature_ativa == -1:
		creature_ativa = 0

	mostrar_texto(criatura_selvagem.nome + " foi capturada!")

	atualizar_interface()

	await get_tree().create_timer(2).timeout

	var mapa_retorno = get_tree().get_meta(
		"mapa_origem_batalha",
		"res://map01.tscn"
	)

	get_tree().change_scene_to_file(mapa_retorno)

func defeat():

	battle_finished = true

	mostrar_texto("Você perdeu!")

	await get_tree().create_timer(2).timeout

	get_tree().change_scene_to_file("GameData.mapa_atual")
	

func atualizar_barras_hp():

	# Vida do jogador
	if player_hp_bar != null:
		player_hp_bar.max_value = player_max_hp
		player_hp_bar.value = player_hp

	# Vida da criatura aliada
	if allied_hp_bar != null:
		if creature_ativa >= 0 and creature_ativa < creatures.size():
			allied_hp_bar.visible = true
			allied_hp_bar.max_value = creatures[creature_ativa].hp_max
			allied_hp_bar.value = creatures[creature_ativa].hp
		else:
			allied_hp_bar.visible = false

	# Vida da criatura inimiga
	if enemy_hp_bar != null:

		var inimigo = obter_criatura_inimiga()

		if inimigo != null:
			enemy_hp_bar.visible = true
			enemy_hp_bar.max_value = inimigo.hp_max
			enemy_hp_bar.value = inimigo.hp
		else:
			enemy_hp_bar.visible = false
	
	# Vida do treinador inimigo
	if enemy_trainer_hp_bar != null:
		if battle_type == "trainer":
			enemy_trainer_hp_bar.visible = true
			enemy_trainer_hp_bar.max_value = enemy_trainer_max_hp
			enemy_trainer_hp_bar.value = enemy_trainer_hp
		else:
			enemy_trainer_hp_bar.visible = false

	# Atualiza as cores
	if player_hp_bar != null:
		atualizar_cor_vida(player_hp_bar)

	if allied_hp_bar != null:
		atualizar_cor_vida(allied_hp_bar)

	if enemy_hp_bar != null:
		atualizar_cor_vida(enemy_hp_bar)

	if enemy_trainer_hp_bar != null:
		atualizar_cor_vida(enemy_trainer_hp_bar)

func atualizar_cor_vida(barra: ProgressBar):
	if barra.max_value <= 0:
		return

	var porcentagem = barra.value / barra.max_value

	var estilo = StyleBoxFlat.new()

	if porcentagem > 0.65:
		estilo.bg_color = Color("#35B94A") # Verde
	elif porcentagem > 0.45:
		estilo.bg_color = Color("#E8BD36") # Amarelo
	else:
		estilo.bg_color = Color("#E04444") # Vermelho

	estilo.corner_radius_top_left = 3
	estilo.corner_radius_top_right = 3
	estilo.corner_radius_bottom_left = 3
	estilo.corner_radius_bottom_right = 3

	barra.add_theme_stylebox_override("fill", estilo)

func criar_estilo(cor: Color) -> StyleBoxFlat:

	var estilo = StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.corner_radius_top_left = 3
	estilo.corner_radius_top_right = 3
	estilo.corner_radius_bottom_left = 3
	estilo.corner_radius_bottom_right = 3

	return estilo

func _on_atacar_pressed():

	if current_turn != "player":
		return

	atacar()
		
func ganhar_experiencia(creature: CreatureData, xp: int):

	creature.experiencia += xp

	mostrar_texto(creature.nome + " ganhou " + str(xp) + " XP!")

	verificar_level_up(creature)
	
func verificar_level_up(creature: CreatureData):

	while creature.experiencia >= creature.experiencia_para_subir:

		creature.experiencia -= creature.experiencia_para_subir

		creature.nivel += 1

		creature.experiencia_para_subir += 50

		creature.hp_max += 10
		creature.ataque += 3
		creature.defesa += 2
		creature.especial += 2
		creature.velocidade += 2

		creature.hp = creature.hp_max

		mostrar_texto(creature.nome + " subiu para o nível " + str(creature.nivel) + "!")
	
func mostrar_creatures():

	if creatures.is_empty():

		mostrar_texto("Você ainda não possui Creatures.")
		return

	for i in range(creatures.size()):

		print(
			str(i + 1) + " - " +
			creatures[i].creature_name +
			" HP: " +
			str(creatures[i].hp) +
			"/" +
			str(creatures[i].max_hp)
		)
		
func _on_creatures_pressed():

	if current_turn != "player":
		return

	if creatures.is_empty():
		mostrar_texto("Você ainda não possui Criaturas.")
		return

	atualizar_interface_creatures()
	creatures_panel.visible = true
	
func critico() -> float:

	if randi_range(1,100) <= 10:
		return 1.5

	return 1.0
	
func usar_pocao():

	if pocao <= 0:

		mostrar_texto("Você não possui Poções.")

		return

	pocao -= 1

	if jogador_esta_lutando():

		player_hp += 30

		if player_hp > player_max_hp:

			player_hp = player_max_hp

	else:

		creatures[creature_ativa].heal(30)

	mostrar_texto("Poção utilizada!")

	atualizar_barras_hp()

	enemy_turn()
	
func usar_super_pocao():

	if super_pocao <= 0:

		mostrar_texto("Você não possui Super Poções.")

		return

	super_pocao -= 1

	if jogador_esta_lutando():

		player_hp += 60

		if player_hp > player_max_hp:

			player_hp = player_max_hp

	else:

		creatures[creature_ativa].heal(60)

	mostrar_texto("Super Poção utilizada!")

	atualizar_barras_hp()

	enemy_turn()
	
func usar_reviver(indice):

	if reviver <= 0:
		mostrar_texto("Você não possui Reviver.")
		return

	if indice >= creatures.size():
		return

	if !creatures[indice].is_defeated():
		mostrar_texto("Essa Creature ainda está viva.")
		return

	reviver -= 1

	creatures[indice].hp = roundi(creatures[indice].hp_max / 2.0)

	mostrar_texto(creatures[indice].nome + " voltou à batalha!")

	atualizar_barras_hp()
	
func usar_restaurador():

	if restaurador <= 0:
		mostrar_texto("Você não possui Restauradores.")
		return

	restaurador -= 1

	mostrar_texto("Energia restaurada!")
	
func fugir():

	if battle_type != "wild":

		mostrar_texto("Não é possível fugir!")

		return

	if randi_range(1,100) <= 70:

		mostrar_texto("Você fugiu!")

		await get_tree().create_timer(1.5).timeout

		get_tree().change_scene_to_file("GameData.mapa_atual")

	else:

		mostrar_texto("Não conseguiu fugir!")

		await get_tree().create_timer(1.0).timeout

		enemy_turn()
		
	mostrar_texto("Abrindo Bolsa...")
	
func acertou(skill:SkillData):

	return randi_range(1,100) <= skill.accuracy
	
func aplicar_status(creature:CreatureData, skill:SkillData):

	if skill.status == "":
		return

	if randi_range(1,100) > skill.status_chance:
		return

	creature.status_effects.append(skill.status)

	mostrar_texto(creature.creature_name + " ficou com " + skill.status + "!")
	
func processar_status(creature:CreatureData):

	if creature.status_effects.has("Queimadura"):

		creature.receive_damage(5)
	
func atualizar_interface():

	atualizar_barras_hp()

func criar_interface_bolsa():

	bolsa_panel = PanelContainer.new()
	bolsa_panel.name = "BolsaPanel"
	bolsa_panel.custom_minimum_size = Vector2(300, 250)
	bolsa_panel.size = Vector2(300, 250)
	bolsa_panel.position = Vector2(400, 100)
	bolsa_panel.z_index = 10

	ui.add_child(bolsa_panel)

	bolsa_lista = VBoxContainer.new()
	bolsa_panel.add_child(bolsa_lista)

	bolsa_panel.visible = false

func criar_interface_creatures():
	creatures_panel = PanelContainer.new()
	creatures_panel.name = "CreaturesPanel"
	creatures_panel.custom_minimum_size = Vector2(300, 250)
	creatures_panel.position = Vector2(400, 100)
	creatures_panel.z_index = 10
	ui.add_child(creatures_panel)

	creatures_lista = VBoxContainer.new()
	creatures_panel.add_child(creatures_lista)

	creatures_panel.visible = false
	
func atualizar_interface_creatures():
	for filho in creatures_lista.get_children():
		filho.queue_free()

	var titulo = Label.new()
	titulo.text = "=== CRIATURAS ==="
	creatures_lista.add_child(titulo)

	if creatures.is_empty():
		var vazio = Label.new()
		vazio.text = "Você não possui criaturas!"
		creatures_lista.add_child(vazio)
	else:
		for i in range(creatures.size()):
			criar_botao_creature(i)

	criar_botao_fechar_creatures()


func criar_botao_creature(indice: int):
	var criatura = creatures[indice]

	var botao = Button.new()
	botao.text = criatura.nome + " - HP: " + str(criatura.hp) + "/" + str(criatura.hp_max)

	botao.disabled = criatura.is_defeated()

	botao.pressed.connect(_on_creature_selecionada.bind(indice))

	creatures_lista.add_child(botao)


func criar_botao_fechar_creatures():
	var botao = Button.new()
	botao.text = "Fechar"
	botao.pressed.connect(fechar_creatures)
	creatures_lista.add_child(botao)


func fechar_creatures():
	creatures_panel.visible = false


func _on_creature_selecionada(indice: int):
	if current_turn != "player":
		return

	creatures_panel.visible = false
	trocar_creature(indice)

func _on_bolsa_pressed():

	if current_turn != "player":
		return

	atualizar_interface_bolsa()
	bolsa_panel.visible = true

func atualizar_interface_bolsa():

	for filho in bolsa_lista.get_children():
		filho.queue_free()

	var titulo = Label.new()
	titulo.text = "=== BOLSA ==="
	bolsa_lista.add_child(titulo)

	if pocao > 0:
		criar_botao_item("Poção x" + str(pocao), "pocao")

	if super_pocao > 0:
		criar_botao_item("Super Poção x" + str(super_pocao), "super_pocao")

	if restaurador > 0:
		criar_botao_item("Restaurador x" + str(restaurador), "restaurador")

	if reviver > 0:
		criar_botao_item("Reviver x" + str(reviver), "reviver")

	if maca > 0:
		criar_botao_item("Maçã x" + str(maca), "maca")

	if limao > 0:
		criar_botao_item("Limão x" + str(limao), "limao")

	if ameixa > 0:
		criar_botao_item("Ameixa x" + str(ameixa), "ameixa")

	if batata_cozida > 0:
		criar_botao_item("Batata cozida x" + str(batata_cozida), "batata_cozida")

	if tomate > 0:
		criar_botao_item("Tomate x" + str(tomate), "tomate")

	if bolsa_lista.get_child_count() == 1:
		var vazio = Label.new()
		vazio.text = "Sua bolsa está vazia!"
		bolsa_lista.add_child(vazio)

	criar_botao_fechar()

func criar_botao_fechar():
	var botao = Button.new()
	botao.text = "Fechar"
	botao.pressed.connect(fechar_bolsa)
	bolsa_lista.add_child(botao)

func fechar_bolsa():
	bolsa_panel.visible = false

func criar_botao_item(nome: String, item: String):
	var botao = Button.new()
	botao.text = nome
	botao.pressed.connect(_on_item_bolsa_pressed.bind(item))
	bolsa_lista.add_child(botao)

func _on_item_bolsa_pressed(item: String):

	if current_turn != "player":
		return

	if quantidade_item(item) <= 0:
		return

	item_em_uso = item

	atualizar_lista_alvos()
	
func quantidade_item(item: String) -> int:

	match item:
		"pocao": return pocao
		"super_pocao": return super_pocao
		"restaurador": return restaurador
		"reviver": return reviver
		"maca": return maca
		"limao": return limao
		"ameixa": return ameixa
		"batata_cozida": return batata_cozida
		"tomate": return tomate

	return 0
	
func atualizar_lista_alvos():

	for filho in bolsa_lista.get_children():
		filho.queue_free()

	var titulo = Label.new()

	if item_em_uso == "reviver":
		titulo.text = "=== REVIVER CRIATURA ==="
	else:
		titulo.text = "=== QUEM DESEJA CURAR? ==="

	bolsa_lista.add_child(titulo)

	# Reviver só pode ser usado em criaturas derrotadas
	if item_em_uso == "reviver":

		for i in range(creatures.size()):

			if creatures[i].is_defeated():
				criar_botao_alvo(
					creatures[i].nome + " - Derrotada",
					i
				)

	# Outros itens podem curar o jogador
	# e qualquer criatura viva
	else:

		criar_botao_alvo(
			"Jogador - HP: " + str(player_hp) + "/" + str(player_max_hp),
			"jogador"
		)

		for i in range(creatures.size()):

			criar_botao_alvo(
				creatures[i].nome + " - HP: " + str(creatures[i].hp) + "/" + str(creatures[i].hp_max),
				i
			)

			criar_botao_voltar_bolsa()
			
func criar_botao_alvo(nome: String, alvo: Variant):

	var botao = Button.new()
	botao.text = nome

	botao.pressed.connect(
		_on_alvo_item_selecionado.bind(alvo)
	)

	bolsa_lista.add_child(botao)
	
func criar_botao_voltar_bolsa():

	var botao = Button.new()
	botao.text = "Voltar"

	botao.pressed.connect(_voltar_lista_bolsa)

	bolsa_lista.add_child(botao)


func _voltar_lista_bolsa():

	item_em_uso = ""
	atualizar_interface_bolsa()
	
func consumir_item(item: String):

	match item:
		"pocao":
			pocao -= 1
		"super_pocao":
			super_pocao -= 1
		"restaurador":
			restaurador -= 1
		"reviver":
			reviver -= 1
		"maca":
			maca -= 1
		"limao":
			limao -= 1
		"ameixa":
			ameixa -= 1
		"batata_cozida":
			batata_cozida -= 1
		"tomate":
			tomate -= 1
			
	GameData.maca = maca
	GameData.ameixa = ameixa
	GameData.limao = limao
	GameData.pocao = pocao
	GameData.super_pocao = super_pocao
	GameData.reviver = reviver
	GameData.restaurador = restaurador
	GameData.batata_cozida = batata_cozida
	GameData.tomate = tomate

func porcentagem_cura(item: String) -> float:

	match item:
		"tomate":
			return 0.05
		"pocao":
			return 0.10
		"limao":
			return 0.20
		"restaurador":
			return 0.30
		"ameixa":
			return 0.40
		"super_pocao":
			return 0.50
		"batata_cozida":
			return 0.70
		"maca":
			return 1.0

	return 0.0
	
func _on_alvo_item_selecionado(alvo: Variant):

	if current_turn != "player":
		return

	if item_em_uso == "reviver":

		if typeof(alvo) != TYPE_INT:
			return

		if alvo < 0 or alvo >= creatures.size():
			return

		if !creatures[alvo].is_defeated():
			return

		creatures[alvo].hp = roundi(
			creatures[alvo].hp_max * 0.5
		)

		mostrar_texto(
			creatures[alvo].nome + " foi revivida!"
		)

	else:

		var porcentagem = porcentagem_cura(item_em_uso)

		if typeof(alvo) == TYPE_STRING and alvo == "jogador":

			if player_hp >= player_max_hp:
				mostrar_texto("O jogador já está com a vida cheia!")
				return

			var cura = roundi(player_max_hp * porcentagem)

			player_hp = min(player_hp + cura, player_max_hp)

			mostrar_texto("A vida do jogador foi restaurada!")

		else:

			if typeof(alvo) != TYPE_INT:
				return

			if alvo < 0 or alvo >= creatures.size():
				return

			if creatures[alvo].is_defeated():
				mostrar_texto("Essa criatura está derrotada! Use Reviver.")
				return

			if creatures[alvo].hp >= creatures[alvo].hp_max:
				mostrar_texto("Essa criatura já está com a vida cheia!")
				return

			var cura = roundi(
				creatures[alvo].hp_max * porcentagem
			)

			creatures[alvo].hp = min(
				creatures[alvo].hp + cura,
				creatures[alvo].hp_max
			)

			mostrar_texto(
				"A vida de " + creatures[alvo].nome + " foi restaurada!"
			)

	consumir_item(item_em_uso)

	item_em_uso = ""
	bolsa_panel.visible = false

	atualizar_barras_hp()

	await get_tree().create_timer(1.0).timeout

	enemy_turn()

func _on_fugir_pressed():

	if battle_finished:
		return

	if battle_type != "wild":
		mostrar_texto("Não é possível fugir!")
		return

	battle_finished = true

	mostrar_texto("Você fugiu!")

	await get_tree().create_timer(1.5).timeout

	print("Mapa salvo: ", GameData.mapa_atual)

	get_tree().change_scene_to_file(GameData.mapa_atual)
