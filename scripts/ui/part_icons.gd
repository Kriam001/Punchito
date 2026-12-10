extends Object
class_name PartIcons

# The one place that decides how body parts (ARM, LEG, HEAD, ACCESSORY) look in texts.
# Texts never name a part with letters: they write a token and it becomes an icon.
#   {ARM}  {LEG}  {HEAD}  {ACCESSORY}   ({ACCESORY}, like the enum, also works)
# Every text that goes through Keywords.apply_to_text (cards, chips, slots, deck
# viewer…) gets the icons. To build a token in code: PartIcons.token(part).
# To change the icons: swap the PNGs, or change ICON_PATHS, ICON_SIZE or icon_color().

const ICON_SIZE := 15
const ICON_PATHS := {
	"ARM": "res://sprites/ui/parts/arm.png",
	"LEG": "res://sprites/ui/parts/leg.png",
	"HEAD": "res://sprites/ui/parts/head.png",
	"ACCESSORY": "res://sprites/ui/parts/accessory.png",
}

static var _regex: RegEx = null


# Token name of a Types.CardSlotType ("" for NOTHING).
static func token_name(part: int) -> String:
	match part:
		Types.CardSlotType.ARM: return "ARM"
		Types.CardSlotType.LEG: return "LEG"
		Types.CardSlotType.HEAD: return "HEAD"
		Types.CardSlotType.ACCESORY: return "ACCESSORY"
	return ""


static func part_of_token(token: String) -> int:
	match token.to_upper():
		"ARM": return Types.CardSlotType.ARM
		"LEG": return Types.CardSlotType.LEG
		"HEAD": return Types.CardSlotType.HEAD
		"ACCESSORY", "ACCESORY": return Types.CardSlotType.ACCESORY
	return Types.CardSlotType.NOTHING


# "{ARM}" etc., to write a part inside a text built in code.
static func token(part: int) -> String:
	return "{%s}" % token_name(part)


# Tint of the icon: the part's colour, a bit lighter so it reads on dark boxes.
static func icon_color(part: int) -> Color:
	return CardStyle.part_color(part).lightened(0.25)


# The part's icon as a texture (white: tint it with icon_color or modulate). null for NOTHING.
static func texture(part: int) -> Texture2D:
	var key := token_name(part)
	if key.is_empty():
		return null
	return load(ICON_PATHS[key])


# BBCode image of the part, for a RichTextLabel.
static func bbcode(part: int, size: int = ICON_SIZE) -> String:
	var key := token_name(part)
	if key.is_empty():
		return ""
	return "[img=%dx%d color=#%s]%s[/img]" % [size, size, icon_color(part).to_html(false), ICON_PATHS[key]]


# Replaces every part token in the text with its icon.
static func apply(text: String) -> String:
	if not text.contains("{"):
		return text
	if _regex == null:
		_regex = RegEx.new()
		_regex.compile("\\{(ARM|LEG|HEAD|ACCESSORY|ACCESORY)\\}")
	var result := ""
	var last := 0
	for m in _regex.search_all(text):
		result += text.substr(last, m.get_start() - last) + bbcode(part_of_token(m.get_string(1)))
		last = m.get_end()
	return result + text.substr(last)
