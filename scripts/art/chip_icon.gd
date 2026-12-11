extends Control
class_name ChipIcon

# A chip drawn as the computer part it is, with its symbol on it:
#   Kind.CPU → player chips: a processor with pins on its four sides; the symbol
#              sits on the die in the middle.
#   Kind.RAM → slot chips: a memory stick with black memory chips and gold
#              contacts; the symbol sits on its label. They plug into the slot's
#              ports, drawn as memory sockets (RamSocket).
#   Kind.USB → card chips: a USB flash drive with its metal connector; they plug
#              into the ports on a card's left edge (CardChipPorts).
# So each kind of chip has its own shape, and the player robot "gets parts".
# make() picks the kind from the chip's class. with_body = false draws only the symbol.
#
# The symbol is chosen from the chip's name (replaces the old two-letter labels).
# Unknown/new chips get a symbol from the words in their name, or a generic
# processor glyph with a name-seeded pattern so each one still looks different.
# Symbol drawing space: origin at the centre, 100 x 100 units.

enum Kind { CPU, RAM, USB }

const METAL := Color(0.78, 0.8, 0.85)
const GOLD := Color(0.95, 0.78, 0.3)
const IC_BLACK := Color(0.07, 0.07, 0.09)
const RAM_ASPECT := 1.75   # shortened on purpose, so 3 fit under a slot
const USB_ASPECT := 2.1

var chip_name: String = ""
var color: Color = Color(0.5, 0.8, 1.0)
var kind: int = Kind.CPU
var with_body: bool = true
var plugged: bool = false   # USB in a card's port: its connector is hidden inside


static func kind_of(chip: Chip) -> int:
	if chip is CardChip:
		return Kind.USB
	if chip is SlotChip:
		return Kind.RAM
	return Kind.CPU


# Width / height that fits the chip's shape (a CPU is square).
static func aspect_of(chip: Chip) -> float:
	match kind_of(chip):
		Kind.RAM:
			return RAM_ASPECT
		Kind.USB:
			return USB_ASPECT
	return 1.0


static func make(chip: Chip, icon_size: Vector2, body: bool = true) -> ChipIcon:
	var icon := ChipIcon.new()
	icon.chip_name = chip.chip_name
	icon.color = chip.color
	icon.kind = kind_of(chip)
	icon.with_body = body
	icon.custom_minimum_size = icon_size
	icon.size = icon_size
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	var sym := Rect2(Vector2.ZERO, size)
	if with_body:
		match kind:
			Kind.CPU:
				sym = _draw_cpu()
			Kind.RAM:
				sym = _draw_ram()
			Kind.USB:
				sym = _draw_usb()
	var s := minf(sym.size.x, sym.size.y) / 100.0
	_draw_symbol(Transform2D(0.0, Vector2(s, s), 0.0, sym.get_center()))
	IconPainter.reset(self)


# The biggest rect of this aspect centred in the control.
func _fit(aspect: float) -> Rect2:
	var w := minf(size.x, size.y * aspect)
	var h := w / aspect
	return Rect2((size - Vector2(w, h)) / 2.0, Vector2(w, h))


func _box(r: Rect2, bg: Color, border: Color, bw: float, radius: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(int(maxf(1.0, round(bw))))
	sb.set_corner_radius_all(int(radius))
	sb.anti_aliasing = true
	sb.draw(get_canvas_item(), r)


# Processor: pins on the four sides, dark package, lighter die with the symbol.
# Returns the rect for the symbol.
func _draw_cpu() -> Rect2:
	var r := _fit(1.0)
	var d := r.size.x
	var inset := d * 0.13
	var body := r.grow(-inset)
	var pins := 5
	var pin_w := maxf(1.0, d * 0.045)
	for i in range(pins):
		var t := body.position + body.size * (float(i) + 0.5) / pins
		draw_rect(Rect2(t.x - pin_w / 2.0, r.position.y + d * 0.02, pin_w, inset), METAL)
		draw_rect(Rect2(t.x - pin_w / 2.0, body.end.y - 1.0, pin_w, inset - d * 0.02), METAL)
		draw_rect(Rect2(r.position.x + d * 0.02, t.y - pin_w / 2.0, inset, pin_w), METAL)
		draw_rect(Rect2(body.end.x - 1.0, t.y - pin_w / 2.0, inset - d * 0.02, pin_w), METAL)
	_box(body, color.darkened(0.72), color, d * 0.03, d * 0.07)
	var die := r.grow(-d * 0.27)
	_box(die, color.darkened(0.5), color.lightened(0.15), 1.0, d * 0.04)
	draw_circle(body.position + Vector2(d * 0.07, d * 0.07), maxf(1.0, d * 0.025), color.lightened(0.3))
	return die.grow(-die.size.x * 0.04)


# Memory stick: board with black memory chips, a label with the symbol in the
# middle and gold contacts along the bottom edge (with the key notch).
func _draw_ram() -> Rect2:
	var r := _fit(RAM_ASPECT)
	var w := r.size.x
	var h := r.size.y
	var contacts_h := h * 0.2
	var board := Rect2(r.position, Vector2(w, h - contacts_h * 0.6))
	_box(board, color.darkened(0.62), color, maxf(1.0, h * 0.05), h * 0.08)
	# Gold contacts with the notch a little left of the middle.
	var n := int(clampf(w / 4.5, 6, 28))
	var pitch := (w - h * 0.2) / n
	var notch := int(n * 0.42)
	for i in range(n):
		if i == notch:
			continue
		var x := r.position.x + h * 0.1 + i * pitch
		draw_rect(Rect2(x + pitch * 0.2, r.end.y - contacts_h, pitch * 0.6, contacts_h * 0.9), GOLD)
	# Memory chips on both sides of the label: two per side, one when it is small
	# (in a slot's port), so the label and its symbol stay readable.
	var small := h < 40.0
	var ic := Vector2(w * (0.17 if small else 0.12), h * 0.44)
	var top := board.position.y + (board.size.y - contacts_h * 0.4 - ic.y) / 2.0
	for x in ([0.05, 0.78] if small else [0.05, 0.2, 0.68, 0.83]):
		var icr := Rect2(Vector2(r.position.x + w * x, top), ic)
		draw_rect(icr, IC_BLACK)
		draw_rect(icr, Color(0.3, 0.3, 0.35), false, 1.0)
	var lw := 0.5 if small else 0.31
	var label := Rect2(Vector2(r.position.x + w * (0.5 - lw / 2.0), board.position.y + board.size.y * 0.08),
		Vector2(w * lw, board.size.y * 0.84 - contacts_h * 0.4))
	_box(label, color.darkened(0.35), color.lightened(0.25), 1.0, h * 0.06)
	return label.grow(-minf(label.size.x, label.size.y) * 0.06)


# USB flash drive: body with the symbol and a metal connector to the right
# (CardChipPorts draws it plugged into the card's left edge, pointing right).
func _draw_usb() -> Rect2:
	var r := _fit(USB_ASPECT)
	var w := r.size.x
	var h := r.size.y
	if not plugged:
		var conn := Rect2(Vector2(r.position.x + w * 0.7, r.position.y + h * 0.22), Vector2(w * 0.3, h * 0.56))
		draw_rect(conn, METAL)
		draw_rect(conn, METAL.darkened(0.35), false, 1.0)
		var hole := Vector2(conn.size.x * 0.22, conn.size.y * 0.2)
		for y in [0.22, 0.58]:
			draw_rect(Rect2(conn.position + Vector2(conn.size.x * 0.4, conn.size.y * y), hole), Color(0.2, 0.2, 0.25))
	var body := Rect2(r.position, Vector2(w * 0.72, h))
	_box(body, color.darkened(0.6), color, maxf(1.0, h * 0.05), h * 0.22)
	# A little LED at the back of the drive.
	draw_circle(body.position + Vector2(w * 0.07, h * 0.5), maxf(1.0, h * 0.06), color.lightened(0.45))
	var sym := Rect2(body.position + Vector2(w * 0.12, h * 0.08), Vector2(w * 0.56, h * 0.84))
	return sym


func _draw_symbol(b: Transform2D) -> void:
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
	elif _has(n, ["purge", "delete", "erase", "burn", "format"]):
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
	elif _has(n, ["boost"]):
		# Empowered: a bolt with a second, smaller one (twice).
		IconPainter.bolt(self, _x(b, Vector2(-10, 0), 1.3), c)
		IconPainter.bolt(self, _x(b, Vector2(22, 8), 0.75), c.lightened(0.3))
	elif n.begins_with("ram"):
		# Buffer: the card stays in the hand.
		IconPainter.card_glyph(self, _x(b, Vector2(0, 2), 1.4), c)
		IconPainter.circular_arrow(self, _x(b, Vector2(0, 0), 1.45), c, 26.0)
	elif _has(n, ["process", "cpu", "unit", "core"]):
		IconPainter.cpu(self, _x(b, Vector2(0, 0), 1.35), c)
	else:
		_draw_generic(b, n)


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
