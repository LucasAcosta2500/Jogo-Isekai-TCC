class_name CreatureData
extends Resource

@export var nome = ""
@export var elemento = "Normal"
@export var sprite_path = ""

@export var nivel = 5
@export var experiencia = 0
@export var experiencia_para_subir = 100

@export var hp_max = 100
@export var hp = 100

@export var ataque = 20
@export var defesa = 15
@export var especial = 10
@export var velocidade = 10
@export var habilidades:Array[String] = []

@export var max_energy = 100

@export var energy = 100

@export var skills : Array[SkillData] = []

@export var status_effects: Array[String] = []

@export var status_turns: Dictionary = {}

func receive_damage(dano: int):

	hp -= dano

	if hp < 0:
		hp = 0
		
func is_defeated() -> bool:

	return hp <= 0
