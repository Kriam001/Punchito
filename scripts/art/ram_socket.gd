extends Control
class_name RamSocket

# A slot's chip port, drawn as a memory socket: a dark groove with a latch at
# each end and the key bump. With a chip, its memory stick (ChipIcon, Kind.RAM)
# sits plugged into the groove. Slot chips are RAM, see ChipIcon.
# Built by Slot._create_port_visual().

const LATCH_W := 3.0
const GROOVE_COL := Color(0.04, 0.04, 0.06, 1.0)
const LATCH_COL := Color(0.55, 0.57, 0.62, 1.0)

var chip: Chip = null
var accent: Color = Color(0.35, 0.35, 0.4, 1.0)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(p_chip: Chip, p_accent: Color) -> void:
	chip = p_chip
	accent = p_accent
	for c in get_children():
		c.queue_free()
	if chip:
		# The stick fills the groove between the latches, a little taller than it.
		var stick := ChipIcon.make(chip, Vector2(size.x - LATCH_W * 2.0 - 2.0, size.y))
		stick.position = Vector2(LATCH_W + 1.0, 0.0)
		add_child(stick)
	queue_redraw()


func _draw() -> void:
	var groove := Rect2(Vector2(LATCH_W, size.y * 0.55), Vector2(size.x - LATCH_W * 2.0, size.y * 0.4))
	if chip == null:
		# Empty: the whole groove is visible, with its contact line and key bump.
		groove = Rect2(Vector2(LATCH_W, size.y * 0.25), Vector2(size.x - LATCH_W * 2.0, size.y * 0.55))
	draw_rect(groove, GROOVE_COL)
	draw_rect(groove, accent, false, 1.0)
	if chip == null:
		draw_line(Vector2(groove.position.x + 3.0, groove.get_center().y),
			Vector2(groove.end.x - 3.0, groove.get_center().y), Color(0.75, 0.6, 0.25, 0.7), 1.0)
		var key_x := groove.position.x + groove.size.x * 0.42
		draw_rect(Rect2(key_x, groove.end.y - 3.0, 2.0, 3.0), accent)
	# Latches at both ends.
	for x in [0.0, size.x - LATCH_W]:
		draw_rect(Rect2(x, size.y * 0.15, LATCH_W, size.y * 0.75), LATCH_COL)
