extends Object
class_name Keywords

# All keyword definitions. Each entry contains:
#   description: String  — tooltip text shown on hover
#   color: Color         — highlight color used in BBCode
#   pattern: String      — (optional) regex pattern to match; defaults to the keyword name.
#                          Use this when multiple word forms should map to the same keyword.
const _CHAIN_DESC: String = "This effect triggers if the previous card played was of the matching type."

const DEFINITIONS: Dictionary = {
	"Slot bonus": {
		"description": "This effect triggers if the card is played in its matching slot.",
		"color": Color(1.0, 0.85, 0.0, 1.0)
	},
	"Shield": {
		"description": "Protects against damage for one turn.",
		"color": Color(0.3, 0.8, 1.0, 1.0)
	},
	"Empowered": {
		"description": "An empowered card or slot triggers an additional time.",
		"color": Color(0.6, 0.3, 1.0, 1.0),
		"pattern": "empower(?:s|ed)?"
	},
	"Chain (ARM)": {
		"description": _CHAIN_DESC,
		"color": Color(1.0, 0.6, 0.1, 1.0),
		"pattern": "Chain \\(ARM\\)"
	},
	"Chain (LEG)": {
		"description": _CHAIN_DESC,
		"color": Color(0.4, 0.95, 0.8, 1.0),
		"pattern": "Chain \\(LEG\\)"
	},
	"Chain (HEAD)": {
		"description": _CHAIN_DESC,
		"color": Color(0.2, 0.4, 0.9, 1.0),
		"pattern": "Chain \\(HEAD\\)"
	},
	"Chain (ACCESORY)": {
		"description": _CHAIN_DESC,
		"color": Color(1.0, 0.2, 0.2, 1.0),
		"pattern": "Chain \\(ACCESORY\\)"
	},
	"Burn": {
		"description": "Burning deals damage at the beginning of the turn. It clears at the end of the turn if no card was executed there.",
		"color": Color(1.0, 0.5, 0.1, 1.0),
		"pattern": "Burn(?:\\s+x\\d+)?"
	},
	"Purge": {
		"description": "This card is destroyed for the rest of the combat when used.",
		"color": Color(0.7, 0.7, 0.7, 1.0),
		"pattern": "Purge[sd]?"
	},
	"Opener": {
		"description": "Triggers if this is the first card executed in the sequence.",
		"color": Color(0.3, 1.0, 0.5, 1.0)
	},
	"Finisher": {
		"description": "Triggers if this is the last card executed in the sequence.",
		"color": Color(1.0, 0.25, 0.25, 1.0)
	},
	"Node": {
		"description": "Triggers if there is a card executed both before and after this one in the sequence.",
		"color": Color(0.4, 0.8, 1.0, 1.0)
	},
	"Short-circuit": {
		"description": "Cannot play cards on their matching slot type.",
		"color": Color(0.3, 0.8, 1.0, 1.0),
		"pattern": "Short-circuit(?:ed)?"
	},
	"Riposte": {
		"description": "Triggers if the player took damage last turn.",
		"color": Color(1.0, 0.85, 0.3, 1.0),
		"pattern": "Riposte"
	},
	"Buffer": {
		"description": "A buffered card is not discarded if still in hand at the end of the turn.",
		"color": Color(0.4, 0.9, 0.5, 1.0),
		"pattern": "Buffer(?:ed)?"
	},
	"Split-second": {
		"description": "If all cards executed in a sequence have Split-second, the turn does not pass to the enemy.",
		"color": Color(1.0, 0.95, 0.4, 1.0),
		"pattern": "Split-second"
	},
	"Echo": {
		"description": "After the full sequence finishes, this card triggers one additional time.",
		"color": Color(0.5, 0.85, 1.0, 1.0),
		"pattern": "Echo"
	},
	"Strength": {
		"description": "Increases the damage of every attack by the indicated amount. Stacks.",
		"color": Color(1.0, 0.7, 0.2, 1.0),
		"pattern": "Strength"
	},
	"Momentum": {
		"description": "Gain that much Strength until the end of the turn.",
		"color": Color(1.0, 0.55, 0.2, 1.0),
		"pattern": "Momentum"
	},
	"Fortified": {
		"description": "The shield is not reset at the start of the next turn.",
		"color": Color(0.35, 0.55, 1.0, 1.0),
		"pattern": "Fortif(?:ied|y)"
	},
	"Evade": {
		"description": "The next attack against you deals 0 damage.",
		"color": Color(0.75, 0.95, 1.0, 1.0),
		"pattern": "Evade[sd]?"
	},
	"Plating": {
		"description": "Gain that much shield at the start of each turn.",
		"color": Color(0.78, 0.82, 0.92, 1.0),
		"pattern": "Plating"
	},
	"Thorns": {
		"description": "Whenever you are attacked, the attacker takes that much damage.",
		"color": Color(0.6, 0.9, 0.3, 1.0),
		"pattern": "Thorns"
	},
	"Break": {
		"description": "Removes all of the target's shield.",
		"color": Color(1.0, 0.4, 0.6, 1.0),
		"pattern": "Break(?:s)?\\b"
	},
	"Weakened": {
		"description": "Attacks deal 25% less (rounded down) while it lasts.",
		"color": Color(0.65, 0.55, 0.85, 1.0),
		"pattern": "Weaken(?:ed|s)?\\b"
	},
	"Fury": {
		"description": "Gain that much Strength at the start of each turn, for the rest of the combat.",
		"color": Color(1.0, 0.3, 0.2, 1.0),
		"pattern": "Fury"
	},
	"Unplayable": {
		"description": "This card can't be placed in a slot. It only takes up room in your hand.",
		"color": Color(0.6, 0.45, 0.3, 1.0),
		"pattern": "Unplayable"
	}
}


# Returns the text with any known keywords wrapped in BBCode highlight + url tags.
# Matching is case-insensitive; the original casing in the text is preserved.
# If a keyword defines a "pattern", that regex is used for matching instead of the keyword name.
static func apply_to_text(text: String) -> String:
	var result := text
	for keyword: String in DEFINITIONS:
		var entry: Dictionary = DEFINITIONS[keyword]
		var hex: String = (entry["color"] as Color).to_html(false)
		var pattern: String = entry.get("pattern", keyword)
		var regex := RegEx.new()
		regex.compile("(?i)" + pattern)
		result = regex.sub(
			result,
			"[url=%s][color=#%s]$0[/color][/url]" % [keyword, hex],
			true
		)
	return result
