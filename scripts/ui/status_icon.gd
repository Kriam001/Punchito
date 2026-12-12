extends Control
class_name StatusIcon

# One status of the player or the enemy as a small round icon: a symbol in the
# status's colour, and its X (stacks) or, without X, the turns left in a corner.
# StatusList.render() puts them in a row under the health bar, left to right in
# the order they were gained; hovering one shows its usual panel beside the
# character. A status waiting for the next turn looks faded.

const SIZE := 28.0

var status: Status = null
var pending := false


static func make(p_status: Status, p_pending: bool = false) -> StatusIcon:
	var icon := StatusIcon.new()
	icon.status = p_status
	icon.pending = p_pending
	icon.custom_minimum_size = Vector2(SIZE, SIZE)
	icon.size = Vector2(SIZE, SIZE)
	icon.mouse_filter = Control.MOUSE_FILTER_STOP
	if p_pending:
		icon.modulate = Color(1, 1, 1, 0.5)
	return icon


# The number in the corner: X, else the turns left, else nothing.
func corner_number() -> String:
	if status.stacks > 0:
		return str(status.stacks)
	if status.duration > 0:
		return str(status.duration)
	return ""


func _draw() -> void:
	if status == null:
		return
	var col := status.color
	var r := Rect2(Vector2.ZERO, size)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.04, 0.07, 0.92)
	sb.border_color = col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(int(size.x / 2.0))
	sb.shadow_color = Color(col, 0.45)
	sb.shadow_size = 4
	sb.anti_aliasing = true
	sb.draw(get_canvas_item(), r)

	var s := size.x / 62.0
	var xf := Transform2D(0.0, Vector2(s, s), 0.0, size / 2.0)
	_draw_glyph(xf, col)
	IconPainter.reset(self)

	var num := corner_number()
	if num != "":
		var font := get_theme_default_font()
		var fs := 11
		var w := font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2(size.x - w + 1.0, size.y + 2.0)
		draw_string_outline(font, pos, num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 1))
		draw_string(font, pos, num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1))


func _x(base: Transform2D, pos: Vector2, k: float = 1.0, rot: float = 0.0) -> Transform2D:
	return base * IconPainter.T(pos, k, rot)


# Symbol by status name (drawing space: about 62 x 62 around the centre).
func _draw_glyph(b: Transform2D, c: Color) -> void:
	match status.status_name:
		"Strength":
			IconPainter.dumbbell(self, _x(b, Vector2.ZERO, 0.85), c)
		"Momentum":
			IconPainter.up_arrow(self, _x(b, Vector2(0, 2), 0.9), c)
		"Plating":
			IconPainter.scrap_shield(self, _x(b, Vector2(0, 2), 0.66), c)
		"Fortified":
			IconPainter.heater_shield(self, _x(b, Vector2(-4, 0), 0.72), c, "chevron")
			IconPainter.padlock(self, _x(b, Vector2(18, 16), 0.45), c)
		"Evade":
			IconPainter.swoosh(self, _x(b, Vector2.ZERO, 0.8), c)
		"Thorns":
			IconPainter.burst(self, _x(b, Vector2.ZERO, 0.8), c, 8)
		"Fury":
			IconPainter.flame(self, _x(b, Vector2(0, 4), 0.85), c)
		"Exposed":
			IconPainter.heater_shield(self, _x(b, Vector2(0, 0), 0.72), c, "chevron")
			IconPainter.cross_mark(self, _x(b, Vector2(0, 0), 0.75), Color(1.0, 0.4, 0.35))
		"Weakened":
			IconPainter.fist(self, _x(b, Vector2(-5, -4), 0.55), c)
			IconPainter.up_arrow(self, _x(b, Vector2(15, 12), 0.42, PI), c)
		"Stunned":
			IconPainter.sparkle(self, _x(b, Vector2(-6, -4), 1.0), c)
			IconPainter.sparkle(self, _x(b, Vector2(12, 10), 0.6), c)
		"Short-circuit":
			IconPainter.bolt(self, _x(b, Vector2.ZERO, 0.8), c)
			IconPainter.cross_mark(self, _x(b, Vector2(10, 10), 0.5), Color(1.0, 0.4, 0.35))
		_:
			# New statuses without a symbol yet: their initial.
			draw_set_transform_matrix(Transform2D.IDENTITY)
			var font := get_theme_default_font()
			var t := status.status_name.substr(0, 1)
			var fs := int(size.y * 0.55)
			var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(font, Vector2((size.x - w) / 2.0, size.y * 0.7), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
