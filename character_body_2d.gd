extends CharacterBody2D

@export var speed: float = 150.0
@export var run_speed: float = 250.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: String = "down"


@onready var area_caverna: Area2D = get_node_or_null("../BaseCaverna2/Area2D")

func salvar_posicao():

	GameData.posicao_jogador = global_position
	GameData.possui_posicao_salva = true

func _physics_process(_delta: float) -> void:

	var direction := Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	var current_speed = speed

	if Input.is_key_pressed(KEY_SHIFT):
		current_speed = run_speed

	velocity = direction * current_speed
	move_and_slide()
	salvar_posicao()

	

	if direction.x != 0:
		if direction.x > 0:
			last_direction = "right"
		else:
			last_direction = "left"

	elif direction.y != 0:
		if direction.y > 0:
			last_direction = "down"
		else:
			last_direction = "up"

	if direction == Vector2.ZERO:
		sprite.play("idle_" + last_direction)
	else:
		sprite.play("walk_" + last_direction)

@onready var gramados = []

var em_gramado = false
var batalha_iniciada = false

func _input(event):
	if event is InputEventKey:
		if event.pressed:
			print("TECLA RECEBIDA: ", event.as_text())

func _ready():

	batalha_iniciada = false

	var mapa_atual = get_tree().current_scene.scene_file_path

	if mapa_atual in [
		"res://map01.tscn",
		"res://map02.tscn",
		"res://map03.tscn",
		"res://map04.tscn"
	]:
		GameData.mapa_atual = mapa_atual

	if GameData.entrando_caverna:

		var ponto = get_node("../PontoEntradaCaverna2")
		global_position = ponto.global_position

		GameData.entrando_caverna = false

	elif GameData.possui_posicao_salva:

		global_position = GameData.posicao_jogador

	for i in range(1, 56):

		var caminho = "../Gramado" + str(i)
		var gramado = get_node_or_null(caminho)

		if gramado != null:
			gramados.append(gramado)


func verificar_gramado():
	em_gramado = false

	for gramado in gramados:
		var area = gramado.get_node_or_null("Area2D")

		if area != null and area.overlaps_body(self):
			em_gramado = true
			return
			
func _process(_delta):

	verificar_gramado()

	var mapa = get_tree().current_scene.scene_file_path

	if mapa == "res://map01.tscn":

		if em_gramado and not batalha_iniciada:
			var chance = randi() % 1000

			if chance < 2:
				iniciar_batalha()
				return

	elif mapa == "res://map02.tscn":

		if verificar_caverna() and not batalha_iniciada:
			var chance = randi() % 1000

			if chance < 2:
				iniciar_batalha_caverna()
				


func iniciar_batalha():
	batalha_iniciada = true

	get_tree().set_meta("mapa_origem_batalha", get_tree().current_scene.scene_file_path)
	get_tree().set_meta("ambiente_batalha", "gramado")

	get_tree().change_scene_to_file("res://battle01.tscn")
	
func iniciar_batalha_caverna():
	batalha_iniciada = true

	get_tree().set_meta("mapa_origem_batalha", get_tree().current_scene.scene_file_path)
	get_tree().set_meta("ambiente_batalha", "caverna")

	get_tree().change_scene_to_file("res://battle02.tscn")
	
func verificar_caverna():

	if area_caverna == null:
		return false

	return area_caverna.overlaps_body(self)
