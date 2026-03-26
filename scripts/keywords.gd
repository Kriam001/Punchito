extends Object
class_name Keywords

# All keyword definitions. Each entry contains:
#   description: String  — tooltip text shown on hover
#   color: Color         — highlight color used in BBCode
#   pattern: String      — (optional) regex pattern to match; defaults to the keyword name.
#                          Use this when multiple word forms should map to the same keyword.
const DEFINITIONS: Dictionary = {
	"Slot bonus": {
		"description": "This effect triggers if the card is played in its matching slot.",
		"color": Color(1.0, 0.85, 0.0, 1.0)
	},
	"Shield": {
		"description": "Protects against damage. Lasts one turn.",
		"color": Color(0.3, 0.8, 1.0, 1.0)
	},
	"Damage": {
		"description": "Deals damage to the enemy and reduces their health.",
		"color": Color(1.0, 0.4, 0.2, 1.0)
	},
	"Empower": {
		"description": "An empowered slot triggers its command an additional time.",
		"color": Color(0.6, 0.3, 1.0, 1.0),
		"pattern": "empower(?:s|ed)?"
	},
	"Combo (ARM)": {
		"description": "Dummy explanation text for keywords",
		"color": Color(1.0, 0.6, 0.1, 1.0),
		"pattern": "Combo \\(ARM\\)"
	},
	"Combo (LEG)": {
		"description": "Dummy explanation text for keywords",
		"color": Color(0.4, 0.95, 0.8, 1.0),
		"pattern": "Combo \\(LEG\\)"
	},
	"Combo (HEAD)": {
		"description": "Dummy explanation text for keywords",
		"color": Color(0.2, 0.4, 0.9, 1.0),
		"pattern": "Combo \\(HEAD\\)"
	},
	"Combo (ACCESORY)": {
		"description": "Dummy explanation text for keywords",
		"color": Color(1.0, 0.2, 0.2, 1.0),
		"pattern": "Combo \\(ACCESORY\\)"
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
