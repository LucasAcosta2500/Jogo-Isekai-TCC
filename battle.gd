extends Node2D

@onready var player_character = $PlayerCharacter
@onready var player_creature = $PlayerCreature
@onready var enemy_character = $EnemyCharacter
@onready var enemy_creature = $EnemyCreature
@onready var dialogue = $DialogueBox/DialogueText


func _ready():

	player_character.visible = true
	player_creature.visible = true

	enemy_character.visible = true
	enemy_creature.visible = true

	entrada_batalha()

	await get_tree().create_timer(0.6).timeout

	mostrar_texto("Um inimigo apareceu!")


func entrada_batalha():

	player_character.position.x -= 100
	player_creature.position.x -= 100

	enemy_character.position.x += 100
	enemy_creature.position.x += 100

	var tween = create_tween()

	tween.tween_property(player_character, "position:x", 130, 0.5)
	tween.parallel().tween_property(player_creature, "position:x", 240, 0.5)
	tween.parallel().tween_property(enemy_character, "position:x", 650, 0.5)
	tween.parallel().tween_property(enemy_creature, "position:x", 520, 0.5)


func mostrar_texto(texto):
	dialogue.text = texto
