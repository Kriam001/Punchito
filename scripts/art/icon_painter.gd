extends RefCounted
class_name IconPainter

# Neon line-art motifs drawn with canvas primitives (no image files needed).
# Every motif draws in its own local units around (0, 0); the caller passes a
# Transform2D (position, scale, rotation, flip) so motifs can be combined freely.
# Used by CardArtIcon (card illustrations), ChipIcon (chips) and slot status badges.

const WHITE_MIX := 0.55

# ── Colour helpers ────────────────────────────────────────────────────────────

static func line_col(c: Color) -> Color:
	return Color(c.lerp(Color.WHITE, WHITE_MIX), c.a)


static func fill_col(c: Color) -> Color:
	return Color(c.r * 0.22, c.g * 0.22, c.b * 0.22, 0.95 * c.a)


static func T(pos: Vector2, s: float = 1.0, rot: float = 0.0, flip: bool = false) -> Transform2D:
	return Transform2D(rot, Vector2(-s if flip else s, s), 0.0, pos)


# ── Low-level neon drawing (in the current local transform) ──────────────────

static func shape(ci: CanvasItem, pts: PackedVector2Array, col: Color, w: float = 2.4, fill: Variant = null) -> void:
	var f: Color = fill_col(col) if fill == null else fill
	if f.a > 0.0:
		ci.draw_colored_polygon(pts, f)
	var closed := pts.duplicate()
	closed.append(pts[0])
	_glow_polyline(ci, closed, col, w)


static func stroke(ci: CanvasItem, pts: PackedVector2Array, col: Color, w: float = 2.4) -> void:
	_glow_polyline(ci, pts, col, w)


static func line(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w: float = 2.4) -> void:
	_glow_polyline(ci, PackedVector2Array([a, b]), col, w)


static func _glow_polyline(ci: CanvasItem, pts: PackedVector2Array, col: Color, w: float) -> void:
	ci.draw_polyline(pts, Color(col, 0.14 * col.a), w * 3.4, true)
	ci.draw_polyline(pts, Color(col, 0.32 * col.a), w * 1.9, true)
	ci.draw_polyline(pts, line_col(col), w, true)


static func arc_pts(c: Vector2, r: Vector2, a0: float, a1: float, n: int = 24) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var a := lerpf(a0, a1, float(i) / n)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts


static func dot(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(c, r * 2.2, Color(col, 0.18 * col.a))
	ci.draw_circle(c, r, line_col(col))


static func rrect(r: Rect2, rad: float, seg: int = 4) -> PackedVector2Array:
	var pts := PackedVector2Array()
	rad = minf(rad, minf(r.size.x, r.size.y) / 2.0)
	var corners := [
		[r.position + Vector2(r.size.x - rad, rad), -PI / 2.0],
		[r.end - Vector2(rad, rad), 0.0],
		[Vector2(r.position.x + rad, r.end.y - rad), PI / 2.0],
		[r.position + Vector2(rad, rad), PI],
	]
	for c in corners:
		for i in range(seg + 1):
			var a: float = c[1] + (PI / 2.0) * i / seg
			pts.append(c[0] + Vector2(cos(a), sin(a)) * rad)
	return pts


static func bezier(p0: Vector2, p1: Vector2, p2: Vector2, n: int = 12) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var t := float(i) / n
		pts.append(p0.lerp(p1, t).lerp(p1.lerp(p2, t), t))
	return pts


static func arrow_head(ci: CanvasItem, tip: Vector2, dir: Vector2, col: Color, size: float = 8.0, w: float = 2.4) -> void:
	dir = dir.normalized()
	var side := dir.orthogonal()
	var pts := PackedVector2Array([tip - dir * size + side * size * 0.7, tip, tip - dir * size - side * size * 0.7])
	stroke(ci, pts, col, w)


# ── Body-part motifs ──────────────────────────────────────────────────────────

# Side view of a clenched fist pointing right (+x). About 56 x 36 units.
static func fist(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf * T(Vector2(8, 0)))
	shape(ci, rrect(Rect2(-36, -11, 14, 22), 3), col)          # wrist cuff
	line(ci, Vector2(-31, -10), Vector2(-31, 10), col, 1.6)
	shape(ci, rrect(Rect2(-24, -18, 34, 36), 9), col)          # back of the hand
	for i in range(4):                                          # knuckles
		shape(ci, rrect(Rect2(2, -18 + i * 9, 18, 9), 4.5), col, 2.0)
	shape(ci, rrect(Rect2(-15, 3, 24, 9), 4.5), col, 2.0)        # thumb


# Boot with a bit of leg, toe pointing right (+x). About 46 x 60 units.
static func boot(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf * T(Vector2(-3, 10)))
	shape(ci, rrect(Rect2(-18, -42, 18, 32), 4), col)           # shin
	line(ci, Vector2(-18, -30), Vector2(0, -30), col, 1.6)
	var b := PackedVector2Array([
		Vector2(-20, -12), Vector2(2, -12), Vector2(4, 1), Vector2(16, 5),
		Vector2(25, 11), Vector2(26, 20), Vector2(-20, 20)])
	shape(ci, b, col)
	line(ci, Vector2(-20, 15), Vector2(26, 15), col, 1.6)       # sole
	line(ci, Vector2(-1, -7), Vector2(7, -3), col, 1.4)         # laces
	line(ci, Vector2(2, -1), Vector2(10, 2), col, 1.4)


# Punchito-style robot head with a screen face. About 50 x 58 units.
static func robot_head(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	line(ci, Vector2(0, -18), Vector2(0, -26), col, 2.0)        # antenna
	dot(ci, Vector2(0, -29), 3.0, col)
	shape(ci, rrect(Rect2(-7, 17, 14, 7), 2), col, 2.0)          # neck
	shape(ci, rrect(Rect2(-26, -7, 5, 12), 2), col, 1.6)         # ear bolts
	shape(ci, rrect(Rect2(21, -7, 5, 12), 2), col, 1.6)
	shape(ci, rrect(Rect2(-22, -18, 44, 36), 7), col)
	shape(ci, rrect(Rect2(-15, -11, 30, 20), 4), col, 1.8, Color(0.02, 0.03, 0.05, 0.95))
	ci.draw_rect(Rect2(-9, -6, 6, 7), line_col(col))             # eyes
	ci.draw_rect(Rect2(3, -6, 6, 7), line_col(col))
	line(ci, Vector2(-5, 5), Vector2(5, 5), col, 1.6)


# Protective helmet seen from the side-front. About 60 x 50 units.
static func helmet(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	# Side view, facing right: rounded shell, open face, peaked visor, ear guard.
	ci.draw_set_transform_matrix(xf)
	var shell := arc_pts(Vector2(0, 4), Vector2(27, 27), PI, TAU - 0.12, 26)
	shell.append_array(PackedVector2Array([
		Vector2(24, 12), Vector2(11, 12), Vector2(6, 22), Vector2(-14, 26), Vector2(-27, 18)]))
	shape(ci, shell, col)
	# Ventilation stripes along the shell.
	for k in [0.55, 0.75]:
		stroke(ci, arc_pts(Vector2(0, 4), Vector2(27 * k, 27 * k), PI + 0.35, TAU - 0.5, 14), col, 1.4)
	shape(ci, PackedVector2Array([Vector2(12, -2), Vector2(36, 3), Vector2(33, 9), Vector2(11, 8)]), col, 2.0)  # visor
	shape(ci, arc_pts(Vector2(-8, 12), Vector2(7, 7), 0, TAU, 16), col, 1.8)                                 # ear guard
	dot(ci, Vector2(-8, 12), 1.8, col)
	stroke(ci, arc_pts(Vector2(0, 4), Vector2(21, 21), PI + 0.5, PI + 1.1, 8), Color(1, 1, 1, 0.9), 1.8)   # shine


# Heater shield. About 48 x 58 units. emblem: "chevron", "plus", "none".
static func heater_shield(ci: CanvasItem, xf: Transform2D, col: Color, emblem: String = "chevron") -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := _heater_points(1.0)
	shape(ci, pts, col)
	stroke(ci, _closed(_heater_points(0.74)), col, 1.4)
	match emblem:
		"chevron":
			stroke(ci, PackedVector2Array([Vector2(-11, -6), Vector2(0, 4), Vector2(11, -6)]), col, 2.6)
			stroke(ci, PackedVector2Array([Vector2(-11, 4), Vector2(0, 14), Vector2(11, 4)]), col, 2.6)
		"plus":
			line(ci, Vector2(0, -12), Vector2(0, 12), col, 3.0)
			line(ci, Vector2(-10, -2), Vector2(10, -2), col, 3.0)


static func _heater_points(k: float) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(-23, -27) * k, Vector2(23, -27) * k, Vector2(23, -3) * k])
	pts.append_array(bezier(Vector2(23, -3) * k, Vector2(21, 20) * k, Vector2(0, 31) * k, 10).slice(1))
	pts.append_array(bezier(Vector2(0, 31) * k, Vector2(-21, 20) * k, Vector2(-23, -3) * k, 10).slice(1))
	return pts


static func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var c := pts.duplicate()
	c.append(pts[0])
	return c


# Shield patched together from scrap plates, held with bolts.
static func scrap_shield(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	shape(ci, _heater_points(1.0), col)
	# Irregular plate seams.
	stroke(ci, PackedVector2Array([Vector2(-23, -8), Vector2(-6, -11), Vector2(4, -3), Vector2(23, -6)]), col, 1.6)
	stroke(ci, PackedVector2Array([Vector2(-6, -11), Vector2(-9, -27)]), col, 1.6)
	stroke(ci, PackedVector2Array([Vector2(4, -3), Vector2(7, 14), Vector2(-14, 18)]), col, 1.6)
	stroke(ci, PackedVector2Array([Vector2(7, 14), Vector2(15, 18)]), col, 1.6)
	for p in [Vector2(-15, -19), Vector2(13, -18), Vector2(-14, 4), Vector2(14, 4), Vector2(0, 22), Vector2(-3, -5)]:
		dot(ci, p, 1.8, col)


# Small hexagonal nut (scrap debris).
static func nut(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := PackedVector2Array()
	for i in range(6):
		var a := TAU * i / 6.0
		pts.append(Vector2(cos(a), sin(a)) * 8.0)
	shape(ci, pts, col, 1.8)
	stroke(ci, arc_pts(Vector2.ZERO, Vector2(3.5, 3.5), 0, TAU, 12), col, 1.4)


static func gear(ci: CanvasItem, xf: Transform2D, col: Color, teeth: int = 8) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := PackedVector2Array()
	for i in range(teeth * 4):
		var a := TAU * i / (teeth * 4.0)
		var r := 20.0 if (i % 4) < 2 else 15.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	shape(ci, pts, col)
	stroke(ci, arc_pts(Vector2.ZERO, Vector2(7, 7), 0, TAU, 16), col, 1.8)


static func dumbbell(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	shape(ci, rrect(Rect2(-28, -3, 56, 6), 3), col, 2.0)
	for sgn in [-1.0, 1.0]:
		var sx: float = sgn
		shape(ci, rrect(Rect2(sx * 26 - 4, -17, 8, 34), 3), col)
		shape(ci, rrect(Rect2(sx * 35 - 4, -12, 8, 24), 3), col)


# ── Effect motifs ─────────────────────────────────────────────────────────────

static func bolt(ci: CanvasItem, xf: Transform2D, col: Color = Color(1.0, 0.9, 0.3)) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := PackedVector2Array([
		Vector2(6, -28), Vector2(-10, 2), Vector2(0, 2), Vector2(-6, 28),
		Vector2(12, -6), Vector2(2, -6), Vector2(10, -28)])
	shape(ci, pts, col, 2.0, Color(col.lerp(Color.WHITE, 0.3), 0.9 * col.a))


static func flame(ci: CanvasItem, xf: Transform2D, col: Color = Color(1.0, 0.5, 0.12)) -> void:
	ci.draw_set_transform_matrix(xf)
	var outer := PackedVector2Array([
		Vector2(0, -30), Vector2(7, -17), Vector2(15, -5), Vector2(17, 7), Vector2(12, 18),
		Vector2(0, 24), Vector2(-12, 18), Vector2(-17, 7), Vector2(-14, -3), Vector2(-9, -11),
		Vector2(-6, -4), Vector2(-4, -17)])
	shape(ci, outer, col, 2.0, Color(col, 0.75 * col.a))
	var inner := PackedVector2Array()
	for p in outer:
		inner.append(p * 0.5 + Vector2(0, 10))
	shape(ci, inner, Color(1.0, 0.9, 0.35, col.a), 1.4, Color(1.0, 0.92, 0.5, 0.9 * col.a))


# Impact star.
static func burst(ci: CanvasItem, xf: Transform2D, col: Color, points: int = 9) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := PackedVector2Array()
	for i in range(points * 2):
		var a := TAU * i / (points * 2.0) - PI / 2.0
		var r := 26.0 if i % 2 == 0 else (11.0 if i % 4 == 1 else 14.0)
		pts.append(Vector2(cos(a), sin(a)) * r)
	shape(ci, pts, col, 2.0, Color(col.lerp(Color.WHITE, 0.25), 0.35 * col.a))


# Horizontal motion lines trailing to the left of (0, 0).
static func speed_lines(ci: CanvasItem, xf: Transform2D, col: Color, n: int = 4, length: float = 40.0) -> void:
	ci.draw_set_transform_matrix(xf)
	var lens := [1.0, 0.65, 0.85, 0.5, 0.75]
	for i in range(n):
		var y := (i - (n - 1) / 2.0) * 9.0
		var l: float = length * lens[i % lens.size()]
		line(ci, Vector2(0, y), Vector2(-l, y), Color(col, 0.85 * col.a), 1.8)


# Curved arrow that sweeps over the top from right to left (a "return" / counter).
static func return_arrow(ci: CanvasItem, xf: Transform2D, col: Color, radius: float = 34.0) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := arc_pts(Vector2.ZERO, Vector2(radius, radius * 0.75), -0.15, -PI + 0.15, 24)
	stroke(ci, pts, col, 2.6)
	var tip := pts[pts.size() - 1]
	arrow_head(ci, tip, tip - pts[pts.size() - 3], col, 9.0, 2.6)


# Concentric ")))" arcs to the right of (0, 0).
static func echo_arcs(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	for i in range(3):
		var r := 8.0 + i * 9.0
		stroke(ci, arc_pts(Vector2.ZERO, Vector2(r, r), -0.9, 0.9, 12), Color(col, (1.0 - i * 0.28) * col.a), 2.2)


# Curved dodge trail ending in an arrow, from left to right.
static func swoosh(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := bezier(Vector2(-40, 10), Vector2(-5, 34), Vector2(36, 4), 16)
	stroke(ci, pts, col, 2.6)
	arrow_head(ci, pts[pts.size() - 1], pts[pts.size() - 1] - pts[pts.size() - 3], col, 9.0, 2.6)
	stroke(ci, bezier(Vector2(-34, 2), Vector2(-8, 22), Vector2(22, 0), 12), Color(col, 0.45 * col.a), 1.6)


static func up_arrow(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	line(ci, Vector2(0, 14), Vector2(0, -12), col, 3.0)
	arrow_head(ci, Vector2(0, -15), Vector2(0, -1), col, 9.0, 3.0)


static func sparkle(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	line(ci, Vector2(0, -8), Vector2(0, 8), col, 1.8)
	line(ci, Vector2(-8, 0), Vector2(8, 0), col, 1.8)
	dot(ci, Vector2.ZERO, 1.8, col)


# Protective aura "(  )" arcs on both sides of (0, 0).
static func aura(ci: CanvasItem, xf: Transform2D, col: Color, radius: float = 38.0) -> void:
	ci.draw_set_transform_matrix(xf)
	for i in range(2):
		var r := radius + i * 8.0
		var a := Color(col, (0.9 - i * 0.4) * col.a)
		stroke(ci, arc_pts(Vector2.ZERO, Vector2(r, r * 0.9), -0.7, 0.7, 12), a, 2.2)
		stroke(ci, arc_pts(Vector2.ZERO, Vector2(r, r * 0.9), PI - 0.7, PI + 0.7, 12), a, 2.2)


static func energy_ring(ci: CanvasItem, xf: Transform2D, col: Color, radius: float = 40.0) -> void:
	ci.draw_set_transform_matrix(xf)
	var dashes := 14
	for i in range(dashes):
		var a0 := TAU * i / dashes
		stroke(ci, arc_pts(Vector2.ZERO, Vector2(radius, radius * 0.8), a0, a0 + TAU / dashes * 0.55, 4), Color(col, 0.8 * col.a), 1.8)


# ── Chip / UI motifs ──────────────────────────────────────────────────────────

static func card_glyph(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	shape(ci, rrect(Rect2(-13, -18, 26, 36), 4), col)
	shape(ci, rrect(Rect2(-8, -12, 16, 12), 2), col, 1.4)
	line(ci, Vector2(-7, 6), Vector2(7, 6), col, 1.4)
	line(ci, Vector2(-7, 11), Vector2(4, 11), col, 1.4)


static func cpu(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	for i in range(4):
		var o := -12.0 + i * 8.0
		line(ci, Vector2(o, -26), Vector2(o, -19), col, 1.8)
		line(ci, Vector2(o, 19), Vector2(o, 26), col, 1.8)
		line(ci, Vector2(-26, o), Vector2(-19, o), col, 1.8)
		line(ci, Vector2(19, o), Vector2(26, o), col, 1.8)
	shape(ci, rrect(Rect2(-19, -19, 38, 38), 5), col)
	shape(ci, rrect(Rect2(-10, -10, 20, 20), 3), col, 1.6)


static func chain_broken(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf * T(Vector2(-17, 8), 1.0, -0.6))
	stroke(ci, _closed(rrect(Rect2(-16, -8, 30, 16), 8)), col, 3.0)
	ci.draw_set_transform_matrix(xf * T(Vector2(17, -8), 1.0, -0.6))
	stroke(ci, _closed(rrect(Rect2(-14, -8, 30, 16), 8)), col, 3.0)
	ci.draw_set_transform_matrix(xf)
	var spark := Color(1.0, 0.95, 0.6, col.a)
	for a in [-1.9, -1.2, 1.25, 1.95]:
		var d := Vector2(cos(a), sin(a))
		line(ci, d * 5.0, d * 12.0, spark, 1.6)


static func rainbow(ci: CanvasItem, xf: Transform2D, alpha: float = 1.0) -> void:
	ci.draw_set_transform_matrix(xf)
	var cols := [Color(1.0, 0.25, 0.3), Color(1.0, 0.6, 0.15), Color(1.0, 0.92, 0.25),
		Color(0.3, 0.95, 0.45), Color(0.3, 0.6, 1.0), Color(0.7, 0.4, 1.0)]
	for i in range(cols.size()):
		var r := 30.0 - i * 4.6
		stroke(ci, arc_pts(Vector2(0, 12), Vector2(r, r), PI, TAU, 24), Color(cols[i], alpha), 2.6)


static func circular_arrow(ci: CanvasItem, xf: Transform2D, col: Color, radius: float = 26.0) -> void:
	ci.draw_set_transform_matrix(xf)
	var pts := arc_pts(Vector2.ZERO, Vector2(radius, radius), -PI * 0.35, PI * 1.35, 28)
	stroke(ci, pts, col, 2.6)
	arrow_head(ci, pts[pts.size() - 1], pts[pts.size() - 1] - pts[pts.size() - 3], col, 8.0, 2.6)


static func parallel_arrows(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	for y in [-10.0, 10.0]:
		line(ci, Vector2(-24, y), Vector2(20, y), col, 3.0)
		arrow_head(ci, Vector2(26, y), Vector2(1, 0), col, 9.0, 3.0)
		dot(ci, Vector2(-26, y), 3.0, col)


static func cross_mark(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	line(ci, Vector2(-9, -9), Vector2(9, 9), col, 3.2)
	line(ci, Vector2(9, -9), Vector2(-9, 9), col, 3.2)


static func padlock(ci: CanvasItem, xf: Transform2D, col: Color) -> void:
	ci.draw_set_transform_matrix(xf)
	stroke(ci, arc_pts(Vector2(0, -6), Vector2(12, 14), PI, TAU, 16), col, 4.0)
	line(ci, Vector2(-12, -6), Vector2(-12, 2), col, 4.0)
	line(ci, Vector2(12, -6), Vector2(12, 2), col, 4.0)
	shape(ci, rrect(Rect2(-19, 0, 38, 28), 5), col)
	ci.draw_circle(Vector2(0, 10), 4.0, line_col(col))
	ci.draw_rect(Rect2(-1.6, 11, 3.2, 9), line_col(col))


static func reset(ci: CanvasItem) -> void:
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
