extends Control
class_name ChipIcon

# Symbol for a chip, chosen from its name (replaces the old two-letter labels).
# Unknown/new chips get a symbol from the words in their name, or a generic
# processor glyph with a name-seeded pattern so each one still looks different.
#
# Drawing space: origin at the centre, 100 x 100 units.

var chip_name: String = ""
var color: Color = Color(0.5, 0.8, 1.0)


static func make(chip: Chip, icon_size: Vector2) -> ChipIcon:
	var icon := ChipIcon.new()
	icon.chip_name = chip.chip_name
	icon.color = chip.color
	icon.custom_minimum_size = icon_size
	icon.size = icon_size
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	var s := minf(size.x, size.y) / 100.0
	var b := Transform2D(0.0, Vector2(s, s), 0.0, size / 2.0)
	var n := chip_name.to_lower()
	var c := color
	if _has(n, ["firewall"]):
		_draw_firewall(b, c)
	elif _has(n, ["overload", "overclock"]):
		IconPainter.flame(self, _x(b, Vector2(0, 2), 1.45), Color(1.0, 0.42, 0.1))
		IconPainter.bolt(self, _x(b, Vector2(0, 4), 0.95), Color(1.0, 0.92, 0.35))
	elif _has(n, ["repair", "kit", "heal"]):
		_draw_repair_kit(b, c)
	elif _has(n, ["rainbow", "prism", "spectrum"]):
		IconPainter.rainbow(self, _x(b, Vector2(0, 4), 1.35))
	elif _has(n, ["offens", "attack", "damage", "fury"]):
		IconPainter.fist(self, _x(b, Vector2(-2, 0), 1.45), c)
	elif _has(n, ["defens", "shield", "guard", "armor"]):
		IconPainter.heater_shield(self, _x(b, Vector2(0, 2), 1.4), c, "chevron")
	elif _has(n, ["efficien", "power", "energy", "charge", "volt"]):
		IconPainter.bolt(self, _x(b, Vector2(0, 0), 1.45), c)
	elif _has(n, ["purge", "delete", "erase", "burn"]):
		IconPainter.card_glyph(self, _x(b, Vector2(-6, 2), 1.5, -0.15), c)
		IconPainter.flame(self, _x(b, Vector2(18, 14), 0.75), Color(1.0, 0.5, 0.12))
		IconPainter.cross_mark(self, _x(b, Vector2(-8, -4), 1.1), Color(1.0, 0.35, 0.3))
	elif _has(n, ["recall", "return", "rewind", "loop"]):
		IconPainter.circular_arrow(self, _x(b, Vector2(0, 0), 1.45), c, 26.0)
		IconPainter.card_glyph(self, _x(b, Vector2(0, 0), 0.85), c)
	elif _has(n, ["combo", "breaker", "chain"]):
		IconPainter.chain_broken(self, _x(b, Vector2(0, 0), 1.45), c)
	elif _has(n, ["parallel", "dual", "twin", "multi"]):
		IconPainter.parallel_arrows(self, _x(b, Vector2(0, 0), 1.4), c)
	elif _has(n, ["process", "cpu", "unit", "core"]):
		IconPainter.cpu(self, _x(b, Vector2(0, 0), 1.35), c)
	else:
		_draw_generic(b, n)
	IconPainter.reset(self)


# Brick wall with flames licking over the top.
func _draw_firewall(b: Transform2D, c: Color) -> void:
	IconPainter.flame(self, _x(b, Vector2(-18, -16), 0.62), Color(1.0, 0.5, 0.12))
	IconPainter.flame(self, _x(b, Vector2(4, -20), 0.8), Color(1.0, 0.5, 0.12))
	IconPainter.flame(self, _x(b, Vector2(22, -14), 0.55), Color(1.0, 0.5, 0.12))
	draw_set_transform_matrix(b)
	var w := 30.0
	var h := 12.0
	for row in range(3):
		var y := -4.0 + row * h
		var off := 0.0 if row % 2 == 0 else -w / 2.0
		for i in range(4):
			var x0 := -45.0 + off + i * w
			var x1 := x0 + w
			x0 = maxf(x0, -45.0)
			x1 = minf(x1, 45.0)
			if x1 - x0 < 4.0:
				continue
			IconPainter.shape(self, IconPainter.rrect(Rect2(x0 + 1.5, y + 1.5, x1 - x0 - 3.0, h - 3.0), 1.5), c, 1.8)


# Wrench crossed with a medical plus.
func _draw_repair_kit(b: Transform2D, c: Color) -> void:
	draw_set_transform_matrix(_x(b, Vector2(-4, 2), 1.0, -0.75))
	IconPainter.shape(self, IconPainter.rrect(Rect2(-7, -10, 14, 48), 5), c, 2.0)
	var jaw := PackedVector2Array([Vector2(-16, -22), Vector2(-16, -36), Vector2(-6, -36), Vector2(-6, -26),
		Vector2(6, -26), Vector2(6, -36), Vector2(16, -36), Vector2(16, -22)])
	var pts := PackedVector2Array()
	pts.append_array(jaw)
	pts.append_array(IconPainter.arc_pts(Vector2(0, -22), Vector2(16, 14), 0.0, PI, 14))
	IconPainter.shape(self, pts, c, 2.0)
	var white := Color(0.95, 1.0, 0.95)
	draw_set_transform_matrix(_x(b, Vector2(22, 20), 1.0))
	var plus := PackedVector2Array([Vector2(-5, -15), Vector2(5, -15), Vector2(5, -5), Vector2(15, -5),
		Vector2(15, 5), Vector2(5, 5), Vector2(5, 15), Vector2(-5, 15), Vector2(-5, 5), Vector2(-15, 5),
		Vector2(-15, -5), Vector2(-5, -5)])
	IconPainter.shape(self, plus, white, 1.8, Color(c, 0.85))


# Processor glyph with a name-seeded circuit pattern for chips without a symbol.
func _draw_generic(b: Transform2D, n: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(n)
	IconPainter.cpu(self, _x(b, Vector2.ZERO, 1.35), color)
	draw_set_transform_matrix(_x(b, Vector2.ZERO, 1.35))
	for i in range(3):
		var a := Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8))
		var e := Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8))
		IconPainter.line(self, a, Vector2(e.x, a.y), color, 1.4)
		IconPainter.line(self, Vector2(e.x, a.y), e, color, 1.4)
		IconPainter.dot(self, e, 1.6, color)


func _x(base: Transform2D, pos: Vector2, s: float = 1.0, rot: float = 0.0) -> Transform2D:
	return base * IconPainter.T(pos, s, rot)


func _has(n: String, words: Array) -> bool:
	for w in words:
		if n.contains(w):
			return true
	return false
