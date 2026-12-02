extends RefCounted

class_name Types

enum Element {
	FIRE,
	WATER,
	EARTH,
	PLANT,
	ICE
}


static func has_advantage(attacker: int, defender: int) -> bool:

	match attacker:

		Element.FIRE:
			return defender == Element.PLANT or defender == Element.ICE

		Element.WATER:
			return defender == Element.FIRE or defender == Element.EARTH or defender == Element.ICE

		Element.EARTH:
			return defender == Element.FIRE

		Element.PLANT:
			return defender == Element.WATER

		Element.ICE:
			return defender == Element.PLANT

	return false


static func has_advantage_against_any(attacker: int, defender_types: Array) -> bool:

	for element in defender_types:

		if has_advantage(attacker, element):
			return true

	return false
