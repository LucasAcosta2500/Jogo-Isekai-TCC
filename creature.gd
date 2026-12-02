extends Resource

# -----------------------------
# Informações básicas
# -----------------------------

@export var creature_name: String = ""

@export var level: int = 1
@export var experience: int = 0

# -----------------------------
# Atributos
# -----------------------------

@export var max_hp: int = 100
@export var hp: int = 100

@export var attack: int = 20
@export var defense: int = 15
@export var special: int = 10

# -----------------------------
# Tipos
# -----------------------------

# Exemplo:
# [Types.Element.FIRE]
# [Types.Element.WATER, Types.Element.ICE]
@export var types: Array[int] = []

# -----------------------------
# Ataques
# -----------------------------

# Depois esse Array armazenará objetos Attack.
@export var skills: Array = []

# -----------------------------
# Sprite da Creature
# -----------------------------

@export var sprite_sheet: Texture2D

# -----------------------------
# Status temporários
# -----------------------------

# Exemplos:
# "Queimadura"
# "Congelado"
# "Molhado"
@export var status_effects: Array[String] = []

# -----------------------------
# Métodos
# -----------------------------

func is_defeated() -> bool:
	return hp <= 0


func receive_damage(damage: int):

	hp -= damage

	if hp < 0:
		hp = 0


func heal(amount: int):

	hp += amount

	if hp > max_hp:
		hp = max_hp


func gain_experience(amount: int):

	experience += amount
