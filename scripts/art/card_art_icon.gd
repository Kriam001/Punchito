extends Control
class_name CardArtIcon

# Illustration drawn inside a card's art box, chosen from the card's name.
#
# Every existing card has a hand-made composition in _draw_named().
# Cards without one (for example new cards) get an automatic composition:
# the name's words pick the main motif (punch -> fist, kick -> boot,
# shield -> shield...) and the extras (multiple -> several, swift -> speed
# lines, burn -> flames...). A small variation seeded by the name keeps two
# similar cards from looking identical.
#
# Drawing space: origin at the centre, 100 units tall (about 195 wide on a card).

var card_name: String = ""
var card_type: int = Types.CardSlotType.NOTHING
var card_subtype: int = 0          # Card.CardSubtype (0 attack, 1 ability, 2 power, 3 scrap)
var main_color: Color = Color(1.0, 0.6, 0.1)

const ELECTRIC := Color(1.0, 0.92, 0.35)
const FIRE := Color(1.0, 0.5, 0.12)
const AURA := Color(0.35, 0.85, 1.0)


func setup(p_name: String, p_type: int, p_subtype: int, p_color: Color) -> void:
	card_name = p_name
	card_type = p_type
	card_subtype = p_subtype
	main_color = p_color
	queue_redraw()


func _draw() -> void:
	var s := size.y / 100.0
	var base := Transform2D(0.0, Vector2(s, s), 0.0, size / 2.0)
	if not _draw_named(card_name.to_lower().strip_edges(), base):
		_draw_generic(base)
	IconPainter.reset(self)


func _x(base: Transform2D, pos: Vector2, s: float = 1.0, rot: float = 0.0, flip: bool = false) -> Transform2D:
	return base * IconPainter.T(pos, s, rot, flip)


func _faded(a: float) -> Color:
	return Color(main_color, a)


# ── Hand-made compositions for the existing cards ────────────────────────────

func _draw_named(n: String, b: Transform2D) -> bool:
	var c := main_color
	match n:
		"strong punch":
			IconPainter.burst(self, _x(b, Vector2(42, -2), 1.25), c)
			IconPainter.speed_lines(self, _x(b, Vector2(-38, 0), 1.0), c, 3, 42)
			IconPainter.fist(self, _x(b, Vector2(2, 0), 1.45), c)
		"multiple punch":
			IconPainter.burst(self, _x(b, Vector2(66, -12), 0.6), c)
			for p in [Vector2(-52, -22), Vector2(-12, 20), Vector2(30, -12)]:
				IconPainter.speed_lines(self, _x(b, p + Vector2(-26, 0), 0.6), c, 3, 26)
				IconPainter.fist(self, _x(b, p, 0.72), c)
		"overloaded punch":
			IconPainter.bolt(self, _x(b, Vector2(-44, -18), 0.55, -0.4), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(46, -22), 0.6, 0.35), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(40, 26), 0.42, 0.9), ELECTRIC)
			IconPainter.flame(self, _x(b, Vector2(-58, 16), 0.5), FIRE)
			IconPainter.fist(self, _x(b, Vector2(0, 4), 1.15), c)
		"swift strike":
			IconPainter.speed_lines(self, _x(b, Vector2(-8, 0), 1.0), c, 5, 80)
			IconPainter.fist(self, _x(b, Vector2(-42, 0), 0.85), _faded(0.18))
			IconPainter.fist(self, _x(b, Vector2(-10, 0), 0.85), _faded(0.38))
			IconPainter.fist(self, _x(b, Vector2(32, 0), 0.9), c)
		"counterattack":
			IconPainter.return_arrow(self, _x(b, Vector2(0, 14), 1.0), AURA, 46.0)
			IconPainter.fist(self, _x(b, Vector2(-8, 16), 0.85, 0.0, true), c)
			IconPainter.burst(self, _x(b, Vector2(-50, 16), 0.55), c)
		"protecting shield":
			IconPainter.aura(self, _x(b, Vector2(0, 2), 1.0), AURA, 40.0)
			IconPainter.heater_shield(self, _x(b, Vector2(0, 2), 1.3), c, "chevron")
		"head protection":
			IconPainter.sparkle(self, _x(b, Vector2(42, -28), 1.0), Color.WHITE)
			IconPainter.sparkle(self, _x(b, Vector2(-46, 22), 0.7), Color.WHITE)
			IconPainter.helmet(self, _x(b, Vector2(0, 4), 1.3), c)
		"scrap shield":
			IconPainter.nut(self, _x(b, Vector2(-54, -18), 0.9, 0.3), c)
			IconPainter.gear(self, _x(b, Vector2(52, 18), 0.5, 0.2), c, 7)
			IconPainter.nut(self, _x(b, Vector2(50, -26), 0.6), c)
			IconPainter.scrap_shield(self, _x(b, Vector2(-2, 2), 1.3), c)
		"headbutt":
			IconPainter.speed_lines(self, _x(b, Vector2(-34, 4), 1.0), c, 4, 40)
			IconPainter.burst(self, _x(b, Vector2(44, -4), 0.95), c)
			IconPainter.robot_head(self, _x(b, Vector2(0, 4), 1.15, 0.35), c)
		"echo kick":
			IconPainter.boot(self, _x(b, Vector2(-46, 6), 0.95, -0.5), _faded(0.16))
			IconPainter.boot(self, _x(b, Vector2(-22, 3), 0.95, -0.5), _faded(0.34))
			IconPainter.boot(self, _x(b, Vector2(6, 0), 0.95, -0.5), c)
			IconPainter.echo_arcs(self, _x(b, Vector2(42, -12), 1.0), c)
		"evasive kick":
			IconPainter.swoosh(self, _x(b, Vector2(-6, 8), 1.1), AURA)
			IconPainter.boot(self, _x(b, Vector2(-40, -2), 0.8, -0.9), _faded(0.22))
			IconPainter.boot(self, _x(b, Vector2(22, -10), 0.95, -0.9), c)
		"powered kick":
			IconPainter.energy_ring(self, _x(b, Vector2(0, 0), 1.0), ELECTRIC, 44.0)
			IconPainter.bolt(self, _x(b, Vector2(-48, -14), 0.5, -0.3), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(50, 16), 0.5, 0.4), ELECTRIC)
			IconPainter.boot(self, _x(b, Vector2(0, 2), 1.05, -0.45), c)
		"dumbell lift", "dumbbell lift":
			IconPainter.up_arrow(self, _x(b, Vector2(-66, -2), 1.0), AURA)
			IconPainter.up_arrow(self, _x(b, Vector2(66, -2), 1.0), AURA)
			IconPainter.sparkle(self, _x(b, Vector2(30, -30), 0.8), Color.WHITE)
			IconPainter.dumbbell(self, _x(b, Vector2(0, 8), 1.2, -0.08), c)
		"uppercut":
			IconPainter.up_arrow(self, _x(b, Vector2(-54, 6), 1.0), AURA)
			IconPainter.burst(self, _x(b, Vector2(26, -30), 0.8), c)
			IconPainter.fist(self, _x(b, Vector2(0, 6), 1.2, -1.2), c)
		"knee strike":
			IconPainter.burst(self, _x(b, Vector2(40, -14), 0.85), c)
			IconPainter.speed_lines(self, _x(b, Vector2(-40, 8), 0.9), c, 3, 36)
			IconPainter.boot(self, _x(b, Vector2(0, 4), 1.1, -1.1), c)
		"haymaker":
			IconPainter.swoosh(self, _x(b, Vector2(-14, 14), 1.15), AURA)
			IconPainter.burst(self, _x(b, Vector2(44, -6), 1.3), c)
			IconPainter.fist(self, _x(b, Vector2(4, 0), 1.6), c)
		"spare battery":
			IconPainter.aura(self, _x(b, Vector2(0, 2), 1.0), AURA, 40.0)
			IconPainter.heater_shield(self, _x(b, Vector2(0, 2), 1.2), c, "plus")
			IconPainter.bolt(self, _x(b, Vector2(-52, -12), 0.55, -0.3), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(52, 14), 0.55, 0.4), ELECTRIC)
		"titan fist":
			IconPainter.burst(self, _x(b, Vector2(0, 0), 1.6), c, 12)
			IconPainter.bolt(self, _x(b, Vector2(-62, -18), 0.55, -0.4), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(62, 20), 0.55, 0.5), ELECTRIC)
			IconPainter.fist(self, _x(b, Vector2(0, 2), 1.75), c)
		"tornado kick":
			IconPainter.circular_arrow(self, _x(b, Vector2(0, 0), 1.0), AURA, 40.0)
			IconPainter.boot(self, _x(b, Vector2(-20, 4), 0.8, -2.2), _faded(0.25))
			IconPainter.boot(self, _x(b, Vector2(4, 0), 1.0, -0.5), c)
		"springboard":
			IconPainter.up_arrow(self, _x(b, Vector2(-56, 0), 1.0), AURA)
			IconPainter.up_arrow(self, _x(b, Vector2(56, 0), 1.0), AURA)
			IconPainter.boot(self, _x(b, Vector2(0, -4), 1.05, -1.3), c)
		"sidestep":
			IconPainter.swoosh(self, _x(b, Vector2(-4, 10), 1.05), AURA)
			IconPainter.boot(self, _x(b, Vector2(-34, 4), 0.85, -0.4), _faded(0.25))
			IconPainter.boot(self, _x(b, Vector2(26, 0), 0.9, -0.4), c)
		"phantom step":
			IconPainter.swoosh(self, _x(b, Vector2(-6, 10), 1.15), AURA)
			IconPainter.boot(self, _x(b, Vector2(-44, 6), 0.9, -0.5), _faded(0.12))
			IconPainter.boot(self, _x(b, Vector2(-14, 3), 0.9, -0.5), _faded(0.28))
			IconPainter.boot(self, _x(b, Vector2(18, 0), 0.9, -0.5), _faded(0.55))
			IconPainter.sparkle(self, _x(b, Vector2(54, -26), 0.9), Color.WHITE)
		"battle plan":
			IconPainter.card_glyph(self, _x(b, Vector2(-34, 6), 1.0, -0.2), _faded(0.5))
			IconPainter.card_glyph(self, _x(b, Vector2(34, 6), 1.0, 0.2), _faded(0.5))
			IconPainter.robot_head(self, _x(b, Vector2(0, 0), 1.0), c)
		"analyze":
			IconPainter.energy_ring(self, _x(b, Vector2(0, 0), 1.0), AURA, 42.0)
			IconPainter.sparkle(self, _x(b, Vector2(48, -26), 0.9), Color.WHITE)
			IconPainter.robot_head(self, _x(b, Vector2(0, 2), 1.05), c)
		"reboot":
			IconPainter.circular_arrow(self, _x(b, Vector2(0, 0), 1.0), AURA, 42.0)
			IconPainter.robot_head(self, _x(b, Vector2(0, 2), 0.95), c)
		"overclock":
			IconPainter.bolt(self, _x(b, Vector2(-56, -14), 0.55, -0.3), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(56, 16), 0.55, 0.4), ELECTRIC)
			IconPainter.flame(self, _x(b, Vector2(54, -24), 0.4), FIRE)
			IconPainter.cpu(self, _x(b, Vector2(0, 2), 1.3), c)
		"mastermind":
			IconPainter.energy_ring(self, _x(b, Vector2(0, 0), 1.0), ELECTRIC, 46.0)
			IconPainter.sparkle(self, _x(b, Vector2(-50, -26), 0.8), Color.WHITE)
			IconPainter.sparkle(self, _x(b, Vector2(52, 24), 0.7), Color.WHITE)
			IconPainter.robot_head(self, _x(b, Vector2(0, 2), 1.2), c)
		"steel plating":
			IconPainter.gear(self, _x(b, Vector2(-54, -16), 0.5, 0.2), c, 7)
			IconPainter.nut(self, _x(b, Vector2(54, 20), 0.7), c)
			IconPainter.heater_shield(self, _x(b, Vector2(0, 2), 1.25), c, "plus")
		"spiked knuckles":
			IconPainter.burst(self, _x(b, Vector2(0, -4), 1.3), _faded(0.5), 14)
			IconPainter.fist(self, _x(b, Vector2(0, 2), 1.3), c)
		"reactor core":
			IconPainter.energy_ring(self, _x(b, Vector2(0, 0), 1.0), FIRE, 46.0)
			IconPainter.bolt(self, _x(b, Vector2(-58, -16), 0.5, -0.3), ELECTRIC)
			IconPainter.bolt(self, _x(b, Vector2(58, 18), 0.5, 0.4), ELECTRIC)
			IconPainter.gear(self, _x(b, Vector2(0, 2), 1.0, 0.1), c, 10)
			IconPainter.flame(self, _x(b, Vector2(0, 0), 0.45), FIRE)
		"rusted scrap":
			# A heap of rusty junk: bent nuts and a broken gear.
			var rust := Color(0.8, 0.42, 0.18)
			IconPainter.gear(self, _x(b, Vector2(-30, 12), 0.75, 0.3), rust, 7)
			IconPainter.nut(self, _x(b, Vector2(30, 18), 0.9, 0.5), rust)
			IconPainter.nut(self, _x(b, Vector2(12, -20), 0.6, -0.2), c)
			IconPainter.gear(self, _x(b, Vector2(54, -16), 0.4, 0.8), c, 6)
			IconPainter.cross_mark(self, _x(b, Vector2(-56, -26), 0.5), rust)
		_:
			return false
	return true


# ── Automatic composition for cards without a hand-made drawing ──────────────

func _draw_generic(b: Transform2D) -> void:
	var n := card_name.to_lower()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(n)
	var c := main_color

	# Main motif from the name, falling back to the card's body part.
	var motif := ""
	if _has(n, ["helmet", "helm"]) or (_has(n, ["head"]) and _has(n, ["protect", "guard", "shield", "armor"])):
		motif = "helmet"
	elif _has(n, ["shield", "guard", "block", "protect", "defen", "barrier", "armor", "wall"]):
		motif = "scrap" if _has(n, ["scrap", "junk"]) else "shield"
	elif _has(n, ["punch", "strike", "jab", "fist", "hook", "uppercut", "blow", "smash", "hit"]):
		motif = "fist"
	elif _has(n, ["kick", "stomp", "sweep", "knee", "leg"]):
		motif = "boot"
	elif _has(n, ["head"]):
		motif = "head"
	elif _has(n, ["lift", "strength", "dumb", "muscle", "train", "bulk", "pump"]):
		motif = "dumbbell"
	else:
		match card_type:
			Types.CardSlotType.ARM: motif = "shield" if card_subtype == 1 else "fist"
			Types.CardSlotType.LEG: motif = "boot"
			Types.CardSlotType.HEAD: motif = "helmet" if card_subtype == 1 else "head"
			_: motif = "gear"

	var count := 1
	if _has(n, ["double", "twin", "dual", "two"]):
		count = 2
	elif _has(n, ["multiple", "multi", "flurry", "combo", "barrage", "triple", "rapid"]):
		count = 3

	var strong := _has(n, ["strong", "power", "heavy", "mega", "giant", "crush", "brutal", "super"])
	var swift := _has(n, ["swift", "quick", "fast", "flash", "speed", "rapid"])
	var echo := _has(n, ["echo", "repeat", "again"])
	var electric := _has(n, ["overload", "electr", "shock", "volt", "thunder", "charge", "spark", "powered"])
	var fire := _has(n, ["burn", "fire", "flame", "blaze", "heat", "ember", "inferno", "overload"])
	var counter := _has(n, ["counter", "riposte", "retaliat", "revenge", "reflect"])
	var evasive := _has(n, ["evasive", "dodge", "slip", "feint", "evade"])
	var scrap := _has(n, ["scrap", "junk", "metal"])

	var main_scale := 1.0 if count == 1 else (0.8 if count == 2 else 0.68)
	if strong:
		main_scale *= 1.2
	var spots: Array[Vector2] = [Vector2(0, 2)]
	if count == 2:
		spots = [Vector2(-28, -12), Vector2(24, 14)]
	elif count == 3:
		spots = [Vector2(-50, -20), Vector2(-8, 20), Vector2(36, -10)]

	# Background effects first.
	if counter:
		IconPainter.return_arrow(self, _x(b, Vector2(0, 14)), AURA, 46.0)
	if evasive:
		IconPainter.swoosh(self, _x(b, Vector2(-6, 10), 1.05), AURA)
	if electric:
		IconPainter.bolt(self, _x(b, Vector2(-50, -16), 0.5, rng.randf_range(-0.5, 0.0)), ELECTRIC)
		IconPainter.bolt(self, _x(b, Vector2(50, 18), 0.5, rng.randf_range(0.2, 0.7)), ELECTRIC)
	if fire:
		IconPainter.flame(self, _x(b, Vector2(rng.randf_range(-62, -50), 18), 0.5), FIRE)
	if scrap:
		IconPainter.nut(self, _x(b, Vector2(-58, -22), 0.8, rng.randf()), c)
		IconPainter.nut(self, _x(b, Vector2(56, 24), 0.6, rng.randf()), c)
	if motif in ["shield", "scrap", "helmet"] and not (counter or evasive):
		IconPainter.aura(self, _x(b, Vector2(0, 2)), AURA, 40.0)
	if strong and motif in ["fist", "boot", "head"]:
		IconPainter.burst(self, _x(b, Vector2(46, -2), 1.0 + rng.randf() * 0.2), c)

	var rot := 0.0
	if motif == "boot":
		rot = -0.5
	elif motif == "head":
		rot = 0.3
	rot += rng.randf_range(-0.08, 0.08)

	for spot in spots:
		if swift:
			IconPainter.speed_lines(self, _x(b, spot + Vector2(-30 * main_scale, 0)), c, 4, 50 * main_scale)
		if echo:
			for g in range(2):
				var off := Vector2(-22.0 * (2 - g), 4.0 * (2 - g)) * main_scale
				_motif(motif, _x(b, spot + off, main_scale, rot), _faded(0.16 + 0.16 * g))
		_motif(motif, _x(b, spot, main_scale, rot), c)
	if echo:
		IconPainter.echo_arcs(self, _x(b, Vector2(46, -10)), c)

	# Name-seeded sparkle so every generic card looks a little different.
	var sp := Vector2(rng.randf_range(-70, 70), rng.randf_range(-34, -24))
	IconPainter.sparkle(self, _x(b, sp, rng.randf_range(0.5, 0.8)), Color(1, 1, 1, 0.8))


func _motif(motif: String, xf: Transform2D, col: Color) -> void:
	match motif:
		"fist": IconPainter.fist(self, xf, col)
		"boot": IconPainter.boot(self, xf, col)
		"head": IconPainter.robot_head(self, xf, col)
		"helmet": IconPainter.helmet(self, xf, col)
		"shield": IconPainter.heater_shield(self, xf, col, "plus")
		"scrap": IconPainter.scrap_shield(self, xf, col)
		"dumbbell": IconPainter.dumbbell(self, xf, col)
		_: IconPainter.gear(self, xf, col)


func _has(n: String, words: Array) -> bool:
	for w in words:
		if n.contains(w):
			return true
	return false
