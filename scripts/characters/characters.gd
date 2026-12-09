extends RefCounted
class_name Characters

# Selectable characters. Each one is a Dictionary with:
# - name, description: shown on the character select screen.
# - max_hp: starting and maximum HP for the run.
# - slots: slot types from left to right in combat.
# - attack_bonus: extra hits (base damage) for ATTACK cards of a part
#   (Types.CardSlotType -> int, can be negative). Applied in Card.get_strength_bonus.
# - starter_deck: scene path -> copies. Empty = GameState.STARTER_DECK_COUNTS.
# - card_pool: scene paths for rewards and the shop. Empty = CardManager.ALL_CARD_SCENES.
# - ink_color, glow_color: tint of the robot sprite on menus.
# Punchito is the default character (also used when none is selected).

const DEFAULT_ID := "punchito"

const ORDER := ["punchito", "marta", "miytko"]

# A function, not a const: Types is an autoload, so its enums are not constant expressions.
static func all() -> Dictionary:
	return {
	"punchito": {
		"name": "Punchito",
		"description": "Punch attacks: +1 damage.\nKick attacks: -1 damage.",
		"max_hp": 30,
		"slots": [Types.CardSlotType.NOTHING, Types.CardSlotType.ARM, Types.CardSlotType.ARM],
		"attack_bonus": {Types.CardSlotType.ARM: 1, Types.CardSlotType.LEG: -1},
		"starter_deck": {},
		"card_pool": [],
		"ink_color": Color(0.88, 0.97, 1.0),
		"glow_color": Color(0.3, 0.8, 1.0),
	},
	"marta": {
		"name": "Marta",
		"description": "Kick attacks: +1 damage.\nPunch attacks: -1 damage.",
		"max_hp": 25,
		"slots": [Types.CardSlotType.LEG, Types.CardSlotType.LEG, Types.CardSlotType.NOTHING],
		"attack_bonus": {Types.CardSlotType.LEG: 1, Types.CardSlotType.ARM: -1},
		"starter_deck": {},
		"card_pool": [],
		"ink_color": Color(0.85, 1.0, 0.92),
		"glow_color": Color(0.3, 1.0, 0.6),
	},
	"miytko": {
		"name": "Miytko",
		"description": "Head attacks: +2 damage.",
		"max_hp": 35,
		"slots": [Types.CardSlotType.HEAD, Types.CardSlotType.HEAD, Types.CardSlotType.HEAD],
		"attack_bonus": {Types.CardSlotType.HEAD: 2},
		"starter_deck": {},
		"card_pool": [],
		"ink_color": Color(0.92, 0.88, 1.0),
		"glow_color": Color(0.65, 0.4, 1.0),
	},
}


static func get_data(id: String) -> Dictionary:
	var data := all()
	return data.get(id, data[DEFAULT_ID])
