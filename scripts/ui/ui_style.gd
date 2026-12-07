extends RefCounted
class_name UIStyle

# Shared neon look for tooltips and small info boxes, so every tooltip in the
# game (cards, chips, slots, shop, statuses) matches the rest of the UI.

const NEUTRAL := Color(0.45, 0.62, 0.95)


# Main tooltip panel: dark glass, coloured border with a soft glow.
static func tooltip_style(accent: Color = NEUTRAL) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.04, 0.075, 0.97)
	s.border_color = Color(accent, 0.95)
	s.set_border_width_all(2)
	s.set_corner_radius_all(9)
	s.shadow_color = Color(accent, 0.35)
	s.shadow_size = 9
	s.anti_aliasing = true
	return s


# Keyword / status box: slimmer border with a thick coloured strip on the left.
static func keyword_style(accent: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.045, 0.055, 0.095, 0.97)
	s.border_color = Color(accent, 0.85)
	s.border_width_left = 4
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.set_corner_radius_all(7)
	s.shadow_color = Color(accent, 0.28)
	s.shadow_size = 6
	s.anti_aliasing = true
	return s
