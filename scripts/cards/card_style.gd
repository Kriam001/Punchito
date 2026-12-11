extends RefCounted
class_name CardStyle

# One place for how a card looks, so the card, the deck viewer and anything else agree:
#   - body part (card_type)    → colour of the illustration only
#   - kind     (card_subtype)  → symbol in the capsule over the top edge (CardTypeTab)
#   - rarity                   → colours of the card itself: frame, boxes, art backdrop


# ── Body part ────────────────────────────────────────────────────────────────

static func part_color(t: int) -> Color:
	match t:
		Types.CardSlotType.ARM: return Color(1.0, 0.6, 0.1)
		Types.CardSlotType.LEG: return Color(0.4, 0.95, 0.8)
		Types.CardSlotType.HEAD: return Color(0.2, 0.4, 0.9)
		Types.CardSlotType.ACCESORY: return Color(1.0, 0.2, 0.2)
	return Color(0.85, 0.85, 0.85)


static func part_name(t: int) -> String:
	match t:
		Types.CardSlotType.ARM: return "Arm"
		Types.CardSlotType.LEG: return "Leg"
		Types.CardSlotType.HEAD: return "Head"
		Types.CardSlotType.ACCESORY: return "Accessory"
	return ""


# ── Kind (Card.CardSubtype) ──────────────────────────────────────────────────

static func subtype_name(s: int) -> String:
	match s:
		Card.CardSubtype.ATTACK: return "Attack"
		Card.CardSubtype.ABILITY: return "Ability"
		Card.CardSubtype.POWER: return "Power"
		Card.CardSubtype.SCRAP: return "Scrap"
	return ""


# ── Rarity (Card.Rarity) ─────────────────────────────────────────────────────
# accent:   frame border, badge ring and rarity text
# box:      name box
# panel:    type / effect / slot-bonus boxes
# frame:    card background behind the boxes
# backdrop: tint of the animated art background

const RARITY_PALETTES := {
	# Common: matte, dark grey. Uncommon: bright, cold silver with a blue tint,
	# so the two are easy to tell apart (they used to look almost the same).
	Card.Rarity.COMMON: {
		"accent": Color(0.48, 0.48, 0.5),
		"box": Color(0.22, 0.22, 0.23),
		"panel": Color(0.13, 0.13, 0.14),
		"frame": Color(0.07, 0.07, 0.075),
		"backdrop": Color(0.36, 0.36, 0.38),
	},
	Card.Rarity.UNCOMMON: {
		"accent": Color(0.8, 0.95, 1.0),
		"box": Color(0.36, 0.5, 0.64),
		"panel": Color(0.15, 0.22, 0.31),
		"frame": Color(0.07, 0.1, 0.15),
		"backdrop": Color(0.55, 0.82, 1.0),
	},
	Card.Rarity.RARE: {
		"accent": Color(1.0, 0.8, 0.28),
		"box": Color(0.55, 0.4, 0.1),
		"panel": Color(0.26, 0.19, 0.06),
		"frame": Color(0.12, 0.085, 0.02),
		"backdrop": Color(1.0, 0.74, 0.22),
	},
	Card.Rarity.MYTHIC: {
		"accent": Color(1.0, 0.3, 0.28),
		"box": Color(0.56, 0.1, 0.11),
		"panel": Color(0.27, 0.06, 0.07),
		"frame": Color(0.13, 0.03, 0.035),
		"backdrop": Color(1.0, 0.22, 0.2),
	},
}


static func rarity_palette(r: int) -> Dictionary:
	return RARITY_PALETTES.get(r, RARITY_PALETTES[Card.Rarity.COMMON])


static func rarity_name(r: int) -> String:
	match r:
		Card.Rarity.UNCOMMON: return "Uncommon"
		Card.Rarity.RARE: return "Rare"
		Card.Rarity.MYTHIC: return "Mythic"
	return "Common"
