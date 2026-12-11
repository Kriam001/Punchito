extends Panel
class_name CardTypeTab

# Capsule sticking out of the card's top edge, starting at the top-right corner,
# with the card's body parts (PartIcons) and then its kinds (CardTypeBadge):
# e.g. [fist][sword]. More parts or kinds make it grow leftwards, like the chip
# ports stack down the left edge. It is drawn behind the frame, so it looks
# attached to it. It has no collision: only the card body counts for slots.
# Built by Card._build_card_visuals(); positions are in CardRoot space.

const SYMBOL := 16.0       # Icon size.
const GAP := 5.0           # Space between icons.
const PAD_X := 8.0         # Space at the capsule's ends.
const HEIGHT := 27.0       # Total height (the bottom 3 px hide behind the frame border).
const RIGHT_INSET := 12.0  # Distance from the card's right edge (clears the rounded corner).

var _style: StyleBoxFlat = null
var _symbols: Array[Control] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style = StyleBoxFlat.new()
	_style.corner_radius_top_left = 9
	_style.corner_radius_top_right = 9
	_style.border_width_left = 3
	_style.border_width_right = 3
	_style.border_width_top = 3
	_style.anti_aliasing = true
	add_theme_stylebox_override("panel", _style)


# parts: Types.CardSlotType values (NOTHING is skipped). kinds: Card.CardSubtype values.
# card_top / card_right: the card's top and right edges in the parent's space.
func setup(parts: Array, kinds: Array, fill: Color, border: Color, card_top: float, card_right: float) -> void:
	_style.bg_color = fill
	_style.border_color = border
	for s in _symbols:
		s.queue_free()
	_symbols.clear()

	for p in parts:
		if p == Types.CardSlotType.NOTHING:
			continue
		var icon := TextureRect.new()
		icon.texture = PartIcons.texture(p)
		icon.modulate = PartIcons.icon_color(p)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_symbols.append(icon)
	for k in kinds:
		var badge := CardTypeBadge.new()
		badge.plain = true
		badge.setup(k, border, fill)
		_symbols.append(badge)

	var n := _symbols.size()
	size = Vector2(n * SYMBOL + max(n - 1, 0) * GAP + PAD_X * 2.0, HEIGHT)
	position = Vector2(card_right - RIGHT_INSET - size.x, card_top - HEIGHT + 3.0)
	var inner_h := HEIGHT - 3.0 - 3.0   # Between the top border and the frame border.
	for i in n:
		var s := _symbols[i]
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.size = Vector2(SYMBOL, SYMBOL)
		s.position = Vector2(PAD_X + i * (SYMBOL + GAP), 3.0 + (inner_h - SYMBOL) / 2.0)
		add_child(s)


func set_border(c: Color) -> void:
	_style.border_color = c
