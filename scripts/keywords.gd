extends Object
class_name Keywords

# All keyword definitions. Each entry contains:
#   description: String  — tooltip text shown on hover
#   color: Color         — highlight color used in BBCode
const DEFINITIONS: Dictionary = {
	"Slot bonus": {
		"description": "Dummy explanation text for keywords",
		"color": Color(1.0, 0.85, 0.0, 1.0)
	}
}


# Returns the text with any known keywords wrapped in BBCode highlight + url tags.
static func apply_to_text(text: String) -> String:
	var result := text
	for keyword: String in DEFINITIONS:
		var hex: String = (DEFINITIONS[keyword]["color"] as Color).to_html(false)
		result = result.replace(
			keyword,
			"[url=%s][color=#%s][b]%s[/b][/color][/url]" % [keyword, hex, keyword]
		)
	return result
