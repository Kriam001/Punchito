extends Control
class_name CardTypeBadge

# Round badge under the card name with a symbol for the card's kind:
#   ATTACK → sword, ABILITY → hourglass (temporary effect), POWER → upward arrow, SCRAP → bent bolt.
# The ring takes the rarity accent colour. Drawn in a 26×26 box.

var subtype: int = 0
var ring_color: Color = Color(0.8, 0.8, 0.8)
var fill_color: Color = Color(0.1, 0.1, 0.1)

const GLYPH := Color(1.0, 1.0, 1.0, 0.95)


func setup(p_subtype: int, p_ring: Color, p_fill: Color) -> void:
	subtype = p_subtype
	ring_color = p_ring
	fill_color = p_fill
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r: float = min(size.x, size.y) / 2.0
	draw_circle(c + Vector2(0, 1.5), r, Color(0, 0, 0, 0.45))   # Drop shadow.
	draw_circle(c, r, fill_color)
	draw_arc(c, r - 1.0, 0.0, TAU, 32, ring_color, 2.0, true)
	var u := r / 10.0   # Glyphs are designed for a 10 px radius (they reach ~7 px).
	match subtype:
		Card.CardSubtype.ATTACK:
			_sword(c, u)
		Card.CardSubtype.ABILITY:
			_hourglass(c, u)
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
	draw_colored_polygon(blade, GLYPH)
	draw_line(c + Vector2(-5.5, 0.8) * u, c + Vector2(-0.8, 5.5) * u, GLYPH, 2.2 * u, true)   # Guard.
	draw_line(c + Vector2(-3.6, 3.6) * u, c + Vector2(-6.4, 6.4) * u, GLYPH, 2.0 * u, true)   # Grip.


func _hourglass(c: Vector2, u: float) -> void:
	# Hourglass: the effect lasts a while (Ability = temporary effect).
	draw_line(c + Vector2(-5.2, -6.6) * u, c + Vector2(5.2, -6.6) * u, GLYPH, 1.8 * u, true)   # Top cap.
	draw_line(c + Vector2(-5.2, 6.6) * u, c + Vector2(5.2, 6.6) * u, GLYPH, 1.8 * u, true)     # Bottom cap.
	var glass := _pts(c, u, [Vector2(-4.2, -5.6), Vector2(4.2, -5.6), Vector2(0.9, 0), Vector2(4.2, 5.6), Vector2(-4.2, 5.6), Vector2(-0.9, 0)])
	draw_colored_polygon(glass, GLYPH)
	# Empty space in the glass: sand has partly fallen.
	var top_air := _pts(c, u, [Vector2(-2.9, -4.6), Vector2(2.9, -4.6), Vector2(1.6, -2.4), Vector2(-1.6, -2.4)])
	draw_colored_polygon(top_air, Color(fill_color, 0.9))
	var bottom_air := _pts(c, u, [Vector2(-0.6, 1.4), Vector2(0.6, 1.4), Vector2(1.9, 3.2), Vector2(-1.9, 3.2)])
	draw_colored_polygon(bottom_air, Color(fill_color, 0.9))


func _arrow(c: Vector2, u: float) -> void:
	var head := _pts(c, u, [Vector2(0, -7.0), Vector2(6.0, -0.8), Vector2(2.4, -0.8), Vector2(2.4, 6.4), Vector2(-2.4, 6.4), Vector2(-2.4, -0.8), Vector2(-6.0, -0.8)])
	draw_colored_polygon(head, GLYPH)


func _bolt(c: Vector2, u: float) -> void:
	# A bent, rusty bolt: hex head and a crooked shank.
	var hex := PackedVector2Array()
	for i in range(6):
		var a := TAU * i / 6.0
		hex.append(c + (Vector2(-2.6, -3.6) + Vector2(cos(a), sin(a)) * 3.2) * u)
	draw_colored_polygon(hex, GLYPH)
	draw_circle(c + Vector2(-2.6, -3.6) * u, 1.1 * u, Color(fill_color, 0.9))
	var shank := PackedVector2Array([c + Vector2(-1.0, -1.2) * u, c + Vector2(1.6, 2.2) * u, c + Vector2(1.0, 6.4) * u])
	draw_polyline(shank, GLYPH, 2.2 * u, true)
	# Rust spots.
	draw_circle(c + Vector2(4.8, -4.6) * u, 0.9 * u, Color(0.85, 0.45, 0.2, 0.95))
	draw_circle(c + Vector2(4.4, 3.4) * u, 0.7 * u, Color(0.85, 0.45, 0.2, 0.95))
