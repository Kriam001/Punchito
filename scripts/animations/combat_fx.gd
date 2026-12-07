extends RefCounted
class_name CombatFX

# Neon combat effects drawn in code: no image files needed.
#
#  strike()        fist / boot / robot head that shoots out of Punchito on a
#                  springy neon arm, hits the enemy and snaps back. Each strike
#                  starts and lands at a slightly different spot.
#  impact()        flash, shockwave rings, impact star, spark lines and debris.
#  shield_fx()     hexagonal energy dome with a shield emblem and rising cells.
#  strength_fx()   golden flame aura, ground shockwave and rising arrows.
#  heal_fx()       green crosses and sparkles rising (enemy heal).
#  orb()           energy orb that flies from one point to another (debuffs).
#  float_text()    floating "+4 SHIELD"-style label.
#
# Every effect is added to `host` (the combat CanvasLayer) above the fighters,
# and its timings go through AnimationConfig.t() so slow motion applies.

const PUNCH_COL := Color(1.0, 0.6, 0.15)
const KICK_COL := Color(0.35, 1.0, 0.8)
const HEAD_COL := Color(0.45, 0.65, 1.0)
const SHIELD_COL := Color(0.35, 0.78, 1.0)
const STRENGTH_COL := Color(1.0, 0.72, 0.2)
const HEAL_COL := Color(0.4, 1.0, 0.5)
const DEBUFF_COL := Color(0.8, 0.4, 1.0)
const ENEMY_HIT_COL := Color(1.0, 0.3, 0.3)

const FX_Z := 120

static var _soft_tex: Texture2D


# ── Shared helpers ────────────────────────────────────────────────────────────

# Bounding box of a sprite in its CanvasLayer's coordinates.
static func sprite_rect(s: Sprite2D) -> Rect2:
	var r := s.get_rect()
	var xf := s.global_transform
	var pts := [xf * r.position, xf * Vector2(r.end.x, r.position.y), xf * r.end, xf * Vector2(r.position.x, r.end.y)]
	var out := Rect2(pts[0], Vector2.ZERO)
	for p: Vector2 in pts:
		out = out.expand(p)
	return out


# Round soft dot used by all particles.
static func soft_texture() -> Texture2D:
	if _soft_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.85))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 32
		t.height = 32
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		_soft_tex = t
	return _soft_tex


static func _add(host: Node, n: CanvasItem) -> void:
	n.z_index = FX_Z
	n.z_as_relative = false
	host.add_child(n)


static func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


static func _ease_out(x: float) -> float:
	return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), 3.0)


static func _ease_back(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	var c := 2.2
	return 1.0 + (c + 1.0) * pow(x - 1.0, 3.0) + c * pow(x - 1.0, 2.0)


# Draws a painter Callable(fx: Fx, p: float) for `life` seconds, p going 0 → 1.
static func spawn(host: Node, pos: Vector2, life: float, painter: Callable) -> Fx:
	var fx := Fx.new()
	fx.position = pos
	fx.life = maxf(life, 0.01)
	fx.painter = painter
	_add(host, fx)
	return fx


# One-shot burst of soft glowing particles.
static func particles(host: Node, pos: Vector2, col: Color, amount: int, params: Dictionary = {}) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.texture = soft_texture()
	p.material = _additive()
	p.amount = amount
	p.one_shot = true
	p.explosiveness = params.get("explosiveness", 1.0)
	p.lifetime = AnimationConfig.t(params.get("lifetime", 0.5))
	p.direction = params.get("direction", Vector2.RIGHT)
	p.spread = params.get("spread", 180.0)
	p.gravity = params.get("gravity", Vector2(0, 520))
	p.initial_velocity_min = params.get("vel_min", 120.0)
	p.initial_velocity_max = params.get("vel_max", 320.0)
	p.damping_min = params.get("damping", 60.0)
	p.damping_max = params.get("damping", 60.0)
	p.scale_amount_min = params.get("scale_min", 0.18)
	p.scale_amount_max = params.get("scale_max", 0.42)
	var shape: int = params.get("shape", -1)
	if shape == CPUParticles2D.EMISSION_SHAPE_RECTANGLE:
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = params.get("extents", Vector2(20, 4))
	elif shape == CPUParticles2D.EMISSION_SHAPE_SPHERE:
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = params.get("radius", 20.0)
	var sc := Curve.new()
	sc.add_point(Vector2(0, 1))
	sc.add_point(Vector2(1, 0.15))
	p.scale_amount_curve = sc
	var ramp := Gradient.new()
	ramp.set_color(0, Color(col.lerp(Color.WHITE, 0.6), 1.0))
	ramp.set_color(1, Color(col, 0.0))
	ramp.add_point(0.3, Color(col, 0.95))
	p.color_ramp = ramp
	_add(host, p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


# Floating label that rises and fades ("+4 SHIELD", "+2 STR"...).
static func float_text(host: Node, pos: Vector2, text: String, col: Color, font_size: int = 22) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.25))
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.05, 0.95))
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_shadow_color", Color(col, 0.6))
	l.add_theme_constant_override("shadow_outline_size", 10)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(host, l)
	l.reset_size()
	l.pivot_offset = l.size / 2.0
	l.position = pos - l.size / 2.0
	l.scale = Vector2(0.4, 0.4)
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "scale", Vector2.ONE, AnimationConfig.t(0.22)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", l.position.y - 46.0, AnimationConfig.t(0.9)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, AnimationConfig.t(0.35)).set_delay(AnimationConfig.t(0.6))
	t.chain().tween_callback(l.queue_free)


# ── Strikes ───────────────────────────────────────────────────────────────────

static func color_for(kind: String) -> Color:
	match kind:
		"kick": return KICK_COL
		"headbutt": return HEAD_COL
	return PUNCH_COL


# Launches a fist ("punch"), boot ("kick") or robot head ("headbutt") from the
# player to a random spot on the enemy. Await `arrived` to deal damage in sync,
# then call impact() at `target`. `index` alternates the arm/leg used.
static func strike(kind: String, player: Player, enemy: Enemy, index: int = 0) -> Strike:
	var host := player.get_parent()
	var pr := sprite_rect(player.player_sprite)
	var er := sprite_rect(enemy.enemy_sprite) if is_instance_valid(enemy) else Rect2(pr.position + Vector2(500, 0), pr.size)
	var s := Strike.new()
	s.kind = kind
	s.col = color_for(kind)
	var side := 1.0 if index % 2 == 0 else -1.0
	match kind:
		"kick":
			s.from = Vector2(pr.end.x - pr.size.x * 0.25, pr.position.y + pr.size.y * randf_range(0.58, 0.7))
			s.to = Vector2(er.position.x + er.size.x * randf_range(0.28, 0.48), er.position.y + er.size.y * randf_range(0.35, 0.65))
			# Sweeping roundhouse arc, higher or flatter each time.
			s.ctrl = (s.from + s.to) / 2.0 + Vector2(randf_range(-60, 40), -randf_range(50.0, 150.0))
			s.size_k = randf_range(1.0, 1.2)
			s.spin = randf_range(-0.9, -0.4)
		"headbutt":
			s.from = Vector2(pr.end.x - pr.size.x * 0.4, pr.position.y + pr.size.y * randf_range(0.12, 0.22))
			s.to = Vector2(er.position.x + er.size.x * randf_range(0.3, 0.5), er.position.y + er.size.y * randf_range(0.18, 0.42))
			s.ctrl = (s.from + s.to) / 2.0 + Vector2(0, randf_range(-50, 25))
			s.size_k = randf_range(1.0, 1.15)
			s.spin = randf_range(0.15, 0.4)
		_:
			s.from = Vector2(pr.end.x - pr.size.x * 0.3, pr.position.y + pr.size.y * (0.42 + side * 0.06) + randf_range(-8, 8))
			s.to = Vector2(er.position.x + er.size.x * randf_range(0.3, 0.5), er.position.y + er.size.y * randf_range(0.3, 0.6))
			s.ctrl = (s.from + s.to) / 2.0 + Vector2(randf_range(-30, 30), side * randf_range(15, 55))
			s.size_k = randf_range(0.95, 1.15)
	s.travel = AnimationConfig.t(randf_range(0.09, 0.12))
	s.linger = AnimationConfig.t(0.16)
	_add(host, s)
	return s


# Lands a strike that reached its target: sound, 1 damage and the impact burst.
static func land(kind: String, player: Player, enemy: Enemy, s: Strike, shake_speed: float) -> void:
	AudioManager.play_sfx(kind)
	impact(player.get_parent(), s.to, color_for(kind), 1.15 if kind == "kick" else 1.0)
	if is_instance_valid(enemy):
		enemy.enemy_take_damage(1, shake_speed)


class Strike extends Node2D:
	signal arrived
	var kind := "punch"
	var col := Color.WHITE
	var from := Vector2.ZERO
	var ctrl := Vector2.ZERO
	var to := Vector2.ZERO
	var size_k := 1.0
	var spin := 0.0
	var travel := 0.1
	var linger := 0.16
	var age := 0.0
	var _hit := false
	var _trail: Array[Vector2] = []

	func _point(t: float) -> Vector2:
		return from.lerp(ctrl, t).lerp(ctrl.lerp(to, t), t)

	func _process(delta: float) -> void:
		age += delta
		if not _hit and age >= travel:
			_hit = true
			arrived.emit()
		if age >= travel + linger:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var flying := age < travel
		var cur: Vector2
		var dir: Vector2
		var alpha := 1.0
		var squash := 1.0
		if flying:
			var t := age / travel
			var e := t * t * (1.6 - 0.6 * t)        # accelerates into the hit
			cur = _point(e)
			dir = (_point(minf(e + 0.05, 1.0)) - _point(maxf(e - 0.05, 0.0))).normalized()
		else:
			# Recoil: squash on contact, then the limb springs back home.
			var k := (age - travel) / linger
			var back := CombatFX._ease_out(maxf(k - 0.25, 0.0) / 0.75)
			cur = to.lerp(from, back * 0.85)
			dir = (to - ctrl).normalized()
			alpha = 1.0 - smoothstep(0.35, 1.0, k)
			squash = 1.0 - 0.22 * (1.0 - smoothstep(0.0, 0.3, k))
		_trail.push_front(cur)
		if _trail.size() > 6:
			_trail.pop_back()

		var c := Color(col, alpha)
		# Springy neon limb from the body to the strike.
		var attach := cur - dir * 26.0 * size_k
		_spring(from, attach, c)
		# Speed streaks and fading after-images while flying.
		if flying:
			var side := dir.orthogonal()
			for i in range(3):
				var off := side * (i - 1) * 11.0 * size_k
				var l := (40.0 + i * 14.0) * size_k
				IconPainter.line(self, attach + off - dir * 4.0, attach + off - dir * l, Color(col, 0.55 - i * 0.12), 2.0)
			for i in [2, 4]:
				if i < _trail.size():
					_motif(_trail[i], dir, Color(col, 0.28 if i == 2 else 0.12), 1.0)
		_motif(cur, dir, c, squash)
		IconPainter.reset(self)

	func _motif(pos: Vector2, dir: Vector2, c: Color, squash: float) -> void:
		var ang := dir.angle()
		var xf := Transform2D(0.0, Vector2(size_k * squash, size_k / maxf(squash, 0.6)), 0.0, pos)
		match kind:
			"kick":
				var p := clampf(age / travel, 0.0, 1.0)
				var rot := ang * 0.45 + spin * (1.0 - p)
				IconPainter.boot(self, xf * IconPainter.T(Vector2.ZERO, 1.0, rot), c)
			"headbutt":
				IconPainter.robot_head(self, xf * IconPainter.T(Vector2.ZERO, 1.0, ang * 0.5 + spin), c)
			_:
				IconPainter.fist(self, xf * IconPainter.T(Vector2.ZERO, 1.0, ang), c)

	func _spring(a: Vector2, b: Vector2, c: Color) -> void:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		var v := b - a
		var length := v.length()
		if length < 4.0:
			return
		var d := v / length
		var n := d.orthogonal()
		var coils := maxi(4, int(length / 14.0))
		var amp := clampf(260.0 / length, 2.5, 7.0)
		var pts := PackedVector2Array()
		var steps := coils * 6
		for i in range(steps + 1):
			var t := float(i) / steps
			var taper := minf(1.0, minf(t, 1.0 - t) * 8.0)
			pts.append(a + v * t + n * sin(t * coils * TAU) * amp * taper)
		IconPainter.stroke(self, pts, Color(c, c.a * 0.85), 1.8)


# ── Impact ────────────────────────────────────────────────────────────────────

static func impact(host: Node, pos: Vector2, col: Color, power: float = 1.0) -> void:
	var rot := randf() * TAU
	var sparks: Array = []
	for i in range(9):
		var a := TAU * i / 9.0 + randf_range(-0.25, 0.25)
		sparks.append([Vector2.from_angle(a), randf_range(34.0, 70.0) * power])
	var flip := randf() < 0.5
	spawn(host, pos, AnimationConfig.t(0.34), func(fx: Fx, p: float) -> void:
		var e := CombatFX._ease_out(p)
		# White core flash.
		if p < 0.35:
			var fa := 1.0 - p / 0.35
			fx.draw_circle(Vector2.ZERO, (30.0 - 18.0 * p) * power, Color(col.lerp(Color.WHITE, 0.4), 0.35 * fa))
			fx.draw_circle(Vector2.ZERO, (16.0 - 10.0 * p) * power, Color(1, 1, 1, 0.9 * fa))
		# Two shockwave rings.
		var r1 := (12.0 + 58.0 * e) * power
		fx.draw_arc(Vector2.ZERO, r1, 0.0, TAU, 40, Color(col, 0.55 * (1.0 - p)), 7.0 * (1.0 - p) + 1.0, true)
		fx.draw_arc(Vector2.ZERO, r1, 0.0, TAU, 40, Color(col.lerp(Color.WHITE, 0.6), 0.9 * (1.0 - p)), 2.0, true)
		var r2 := (6.0 + 34.0 * CombatFX._ease_out(p * 1.4)) * power
		fx.draw_arc(Vector2.ZERO, r2, 0.0, TAU, 32, Color(Color.WHITE, 0.6 * (1.0 - p)), 1.5, true)
		# Spark lines flying outward.
		for s in sparks:
			var d: Vector2 = s[0]
			var l: float = s[1]
			var a0 := d * (10.0 + l * e)
			var a1 := d * (10.0 + l * e * 0.55)
			IconPainter.line(fx, a0, a1, Color(col.lerp(Color.WHITE, 0.3), 1.0 - p), 2.2)
		# Comic impact star that pops and fades.
		if p < 0.7:
			var k := p / 0.7
			var sc := (0.7 + 0.6 * CombatFX._ease_back(k * 1.6)) * power
			IconPainter.burst(fx, IconPainter.T(Vector2.ZERO, sc, rot + k * 0.4, flip), Color(col, 1.0 - k * k))
		IconPainter.reset(fx))
	particles(host, pos, col, int(14 * power), {
		"lifetime": 0.45, "vel_min": 140.0, "vel_max": 360.0 * power, "gravity": Vector2(0, 700),
		"scale_min": 0.16, "scale_max": 0.36})


# ── Abilities ─────────────────────────────────────────────────────────────────

# Hexagonal energy dome around a fighter, with a shield emblem popping out.
static func shield_fx(host: Node, sprite: Sprite2D, amount: int, col: Color = SHIELD_COL) -> Fx:
	var r := sprite_rect(sprite)
	var center := r.get_center()
	var radii := Vector2(maxf(r.size.x * 0.62, 70.0), maxf(r.size.y * 0.6, 80.0))
	var hexes: Array = []
	var hs := 13.0
	var row := 0
	var y := -radii.y
	while y <= radii.y:
		var x := -radii.x + (hs * 0.87 if row % 2 == 1 else 0.0)
		while x <= radii.x:
			var q := Vector2(x / radii.x, y / radii.y)
			if q.length() < 0.86:
				hexes.append([Vector2(x, y), q.length(), randf()])
			x += hs * 1.74
		y += hs * 1.5
		row += 1
	var fx := spawn(host, center, AnimationConfig.t(1.0), func(f: Fx, p: float) -> void:
		var grow := CombatFX._ease_back(p / 0.22)
		var fade := 1.0 - smoothstep(0.7, 1.0, p)
		var rr := radii * (0.3 + 0.7 * grow)
		# Bubble fill and bright rim.
		var ring := IconPainter.arc_pts(Vector2.ZERO, rr, 0.0, TAU, 48)
		f.draw_colored_polygon(ring, Color(col, 0.10 * fade))
		IconPainter.stroke(f, ring, Color(col, 0.95 * fade), 2.6)
		# Hex cells: brighter near the rim, with a light sweep crossing the dome.
		var sweep := lerpf(-1.4, 1.4, clampf(p / 0.75, 0.0, 1.0))
		for h in hexes:
			var hp: Vector2 = h[0] * (0.3 + 0.7 * grow)
			var rim: float = pow(h[1], 3.0)
			var lit := exp(-pow((hp.x / radii.x + hp.y / radii.y * 0.4) - sweep, 2.0) * 9.0)
			var a := (0.10 + 0.5 * rim + 0.7 * lit) * fade * smoothstep(0.0, 0.25, p - h[2] * 0.12)
			if a < 0.03:
				continue
			var pts := PackedVector2Array()
			for k in range(7):
				var ang := PI / 6.0 + TAU * k / 6.0
				pts.append(hp + Vector2(cos(ang), sin(ang)) * hs * 0.82)
			f.draw_polyline(pts, Color(col.lerp(Color.WHITE, lit * 0.6), a), 1.2, true)
		# Shield emblem popping in front.
		var ek := clampf((p - 0.08) / 0.3, 0.0, 1.0)
		if ek > 0.0:
			# Pops in front, then dissolves so the fighter shows through the dome.
			var ea := 1.0 - smoothstep(0.38, 0.62, p)
			if ea > 0.0:
				var es := 1.1 * CombatFX._ease_back(ek) * (1.0 + 0.25 * smoothstep(0.38, 0.62, p))
				IconPainter.heater_shield(f, IconPainter.T(Vector2(0, -4), es), Color(col, ea), "chevron")
		IconPainter.reset(f))
	fx.z_index = FX_Z - 1
	particles(host, center + Vector2(0, radii.y * 0.4), col, 26, {
		"lifetime": 0.9, "explosiveness": 0.6, "direction": Vector2.UP, "spread": 50.0,
		"gravity": Vector2(0, -160), "vel_min": 40.0, "vel_max": 130.0, "damping": 20.0,
		"shape": CPUParticles2D.EMISSION_SHAPE_RECTANGLE, "extents": Vector2(radii.x * 0.8, 10)})
	float_text(host, Vector2(center.x, r.position.y - 48), "+%d SHIELD" % amount, col)
	return fx


# Golden power-up: flame aura rising from the feet, ground shockwave, arrows.
static func strength_fx(host: Node, sprite: Sprite2D, amount: int, col: Color = STRENGTH_COL) -> Fx:
	var r := sprite_rect(sprite)
	var feet := Vector2(r.get_center().x, r.end.y - 6)
	var center := r.get_center()
	var arrows: Array = []
	for i in range(5):
		arrows.append([randf_range(-r.size.x * 0.65, r.size.x * 0.65), randf_range(0.0, 0.35), randf_range(0.7, 1.1)])
	var fx := spawn(host, Vector2.ZERO, AnimationConfig.t(1.05), func(f: Fx, p: float) -> void:
		# Ground shockwaves.
		for i in range(2):
			var k := clampf((p - i * 0.12) / 0.5, 0.0, 1.0)
			if k > 0.0 and k < 1.0:
				var e := CombatFX._ease_out(k)
				var rad := Vector2(30.0 + 110.0 * e, (30.0 + 110.0 * e) * 0.22)
				IconPainter.stroke(f, IconPainter.arc_pts(feet, rad, 0.0, TAU, 40), Color(col, 1.0 - k), 3.0 - i)
		# Pulsing aura outline around the body.
		var fade := 1.0 - smoothstep(0.7, 1.0, p)
		var pulse := 1.0 + 0.05 * sin(p * 30.0)
		var ar := Vector2(r.size.x * 0.62, r.size.y * 0.58) * pulse * (0.85 + 0.15 * CombatFX._ease_out(p * 3.0))
		f.draw_colored_polygon(IconPainter.arc_pts(center, ar, 0.0, TAU, 40), Color(col, 0.10 * fade))
		IconPainter.stroke(f, IconPainter.arc_pts(center, ar, 0.0, TAU, 40), Color(col, 0.55 * fade), 2.0)
		# Arrows rising along the body.
		for a in arrows:
			var k := clampf((p - a[1]) / 0.55, 0.0, 1.0)
			if k <= 0.0 or k >= 1.0:
				continue
			var pos := Vector2(center.x + a[0], r.end.y - r.size.y * 1.1 * CombatFX._ease_out(k))
			IconPainter.up_arrow(f, IconPainter.T(pos, a[2]), Color(col, sin(k * PI)))
		IconPainter.reset(f))
	fx.z_index = FX_Z - 1
	# Flames licking upward from the feet.
	particles(host, feet, Color(1.0, 0.45, 0.1), 46, {
		"lifetime": 0.7, "explosiveness": 0.15, "direction": Vector2.UP, "spread": 18.0,
		"gravity": Vector2(0, -260), "vel_min": 60.0, "vel_max": 180.0, "damping": 10.0,
		"scale_min": 0.3, "scale_max": 0.7,
		"shape": CPUParticles2D.EMISSION_SHAPE_RECTANGLE, "extents": Vector2(r.size.x * 0.45, 6)})
	particles(host, center, col, 20, {
		"lifetime": 0.6, "vel_min": 120.0, "vel_max": 260.0, "gravity": Vector2(0, -120),
		"scale_min": 0.12, "scale_max": 0.26})
	float_text(host, Vector2(center.x, r.position.y - 50), "+%d STR" % amount, col, 24)
	return fx


# Green crosses and sparkles rising around a fighter.
static func heal_fx(host: Node, sprite: Sprite2D, amount: int, col: Color = HEAL_COL) -> Fx:
	var r := sprite_rect(sprite)
	var crosses: Array = []
	for i in range(7):
		crosses.append([Vector2(randf_range(r.position.x, r.end.x), randf_range(r.get_center().y, r.end.y)), randf_range(0.0, 0.4), randf_range(0.7, 1.2)])
	var fx := spawn(host, Vector2.ZERO, AnimationConfig.t(1.0), func(f: Fx, p: float) -> void:
		for c in crosses:
			var k := clampf((p - c[1]) / 0.6, 0.0, 1.0)
			if k <= 0.0 or k >= 1.0:
				continue
			var pos: Vector2 = c[0] + Vector2(0, -90.0 * CombatFX._ease_out(k))
			var s: float = 7.0 * c[2]
			var a := Color(col, sin(k * PI))
			IconPainter.line(f, pos + Vector2(0, -s), pos + Vector2(0, s), a, 3.0)
			IconPainter.line(f, pos + Vector2(-s, 0), pos + Vector2(s, 0), a, 3.0))
	particles(host, Vector2(r.get_center().x, r.end.y), col, 24, {
		"lifetime": 0.9, "explosiveness": 0.4, "direction": Vector2.UP, "spread": 25.0,
		"gravity": Vector2(0, -150), "vel_min": 40.0, "vel_max": 120.0, "damping": 15.0,
		"shape": CPUParticles2D.EMISSION_SHAPE_RECTANGLE, "extents": Vector2(r.size.x * 0.5, 6)})
	float_text(host, Vector2(r.get_center().x, r.position.y - 48), "+%d HP" % amount, col)
	return fx


# Energy orb flying from `a` to `b` along an arc. Await `arrived` on the result.
static func orb(host: Node, a: Vector2, b: Vector2, col: Color) -> Strike:
	var o := Orb.new()
	o.col = col
	o.from = a
	o.to = b
	o.ctrl = (a + b) / 2.0 + Vector2(0, -randf_range(80, 140))
	o.travel = AnimationConfig.t(0.32)
	o.linger = 0.02
	_add(host, o)
	return o


class Orb extends Strike:
	func _draw() -> void:
		var t := clampf(age / travel, 0.0, 1.0)
		var cur := _point(t * t * (1.6 - 0.6 * t))
		_trail.push_front(cur)
		if _trail.size() > 10:
			_trail.pop_back()
		for i in range(_trail.size()):
			var k := 1.0 - float(i) / _trail.size()
			draw_circle(_trail[i], 9.0 * k, Color(col, 0.25 * k))
		draw_circle(cur, 16.0, Color(col, 0.22))
		draw_circle(cur, 9.0, Color(col, 0.6))
		draw_circle(cur, 5.0, Color(1, 1, 1, 0.95))


# Generic effect node: calls painter(fx, progress) every frame until done.
class Fx extends Node2D:
	signal finished
	var life := 0.5
	var age := 0.0
	var painter: Callable

	func _process(delta: float) -> void:
		age += delta
		if age >= life:
			finished.emit()
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		painter.call(self, clampf(age / life, 0.0, 1.0))
