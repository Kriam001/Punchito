extends Control
class_name CardTypeBadge

# Symbol for the card's kind:
#   ATTACK → sword, ABILITY → light bulb, POWER → upward arrow, SCRAP → bent bolt.
# On the card it sits in the type line, next to the body part icon, as a bare glyph
# (plain = true). With plain = false it is drawn inside a round badge whose ring takes
# the rarity accent colour.

var subtype: int = 0
var ring_color: Color = Color(0.8, 0.8, 0.8)
var fill_color: Color = Color(0.1, 0.1, 0.1)
var plain: bool = false
var glyph_color: Color = Color(1.0, 1.0, 1.0, 0.95)



func setup(p_subtype: int, p_ring: Color, p_fill: Color) -> void:
	subtype = p_subtype
	ring_color = p_ring
	fill_color = p_fill
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r: float = min(size.x, size.y) / 2.0
	var u := r / 10.0   # Glyphs are designed for a 10 px radius (they reach ~7 px).
	if plain:
		u = r / 7.2      # Bare glyph: fill the box.
	else:
		draw_circle(c + Vector2(0, 1.5), r, Color(0, 0, 0, 0.45))   # Drop shadow.
		draw_circle(c, r, fill_color)
		draw_arc(c, r - 1.0, 0.0, TAU, 32, ring_color, 2.0, true)
	match subtype:
		Card.CardSubtype.ATTACK:
			_sword(c, u)
		Card.CardSubtype.ABILITY:
			_bulb(c, u)
		Card.CardSubtype.POWER:
			_arrow(c, u)
		Card.CardSubtype.SCRAP:
			_bolt(c, u)


func _pts(c: Vector2, u: float, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(c + (p as Vector2) * u)
	return out


func _sword(c: Vector2, u: float) -> void:
	# Diagonal sword pointing up-right.
	var blade := _pts(c, u, [Vector2(6.5, -6.5), Vector2(5.5, -3.2), Vector2(-2.2, 4.5), Vector2(-4.5, 2.2), Vector2(3.2, -5.5)])
	draw_colored_polygon(blade, glyph_color)
	draw_line(c + Vector2(-5.5, 0.8) * u, c + Vector2(-0.8, 5.5) * u, glyph_color, 2.2 * u, true)   # Guard.
	draw_line(c + Vector2(-3.6, 3.6) * u, c + Vector2(-6.4, 6.4) * u, glyph_color, 2.0 * u, true)   # Grip.


func _bulb(c: Vector2, u: float) -> void:
	# Light bulb: an idea, a trick for this turn (Ability = temporary effect).
	var bc := Vector2(0, -2.4)
	var glass := PackedVector2Array()
	for i in range(24):
		var a := deg_to_rad(232.0 - 284.0 * i / 23.0)   # Round top, open at the bottom.
		glass.append(c + (bc + Vector2(cos(a), -sin(a)) * 5.0) * u)
	glass.append(c + Vector2(2.4, 3.2) * u)
	glass.append(c + Vector2(-2.4, 3.2) * u)
	draw_colored_polygon(glass, glyph_color)
	# Screw base: two bands and a small tip.
	var hole := Color(fill_color, 0.9) if not plain else Color(0, 0, 0, 0.55)
	draw_rect(Rect2(c + Vector2(-2.6, 3.9) * u, Vector2(5.2, 1.3) * u), glyph_color)
	draw_rect(Rect2(c + Vector2(-2.6, 5.6) * u, Vector2(5.2, 1.3) * u), glyph_color)
	draw_rect(Rect2(c + Vector2(-1.2, 7.0) * u, Vector2(2.4, 0.8) * u), glyph_color)
	# Shine on the glass.
	draw_arc(c + bc * u, 3.0 * u, deg_to_rad(190), deg_to_rad(250), 6, hole, 1.1 * u, true)


func _arrow(c: Vector2, u: float) -> void:
	var head := _pts(c, u, [Vector2(0, -7.0), Vector2(6.0, -0.8), Vector2(2.4, -0.8), Vector2(2.4, 6.4), Vector2(-2.4, 6.4), Vector2(-2.4, -0.8), Vector2(-6.0, -0.8)])
	draw_colored_polygon(head, glyph_color)


func _bolt(c: Vector2, u: float) -> void:
	# A bent, rusty bolt: hex head and a crooked shank.
	var hex := PackedVector2Array()
	for i in range(6):
		var a := TAU * i / 6.0
		hex.append(c + (Vector2(-2.6, -3.6) + Vector2(cos(a), sin(a)) * 3.2) * u)
	draw_colored_polygon(hex, glyph_color)
	draw_circle(c + Vector2(-2.6, -3.6) * u, 1.1 * u, Color(fill_color, 0.9))
	var shank := PackedVector2Array([c + Vector2(-1.0, -1.2) * u, c + Vector2(1.6, 2.2) * u, c + Vector2(1.0, 6.4) * u])
	draw_polyline(shank, glyph_color, 2.2 * u, true)
	# Rust spots.
	draw_circle(c + Vector2(4.8, -4.6) * u, 0.9 * u, Color(0.85, 0.45, 0.2, 0.95))
	draw_circle(c + Vector2(4.4, 3.4) * u, 0.7 * u, Color(0.85, 0.45, 0.2, 0.95))
