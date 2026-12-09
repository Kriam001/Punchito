extends Control
class_name CardChipPorts

# Chip ports on a card's left edge, from the top-left corner downwards, like USB
# ports. Empty ports are dark sockets; a plugged chip sticks out of the edge in the
# chip's colour. Built by Card._build_card_visuals(); the origin is the card's
# top-left corner.

const FIRST_Y := 12.0      # Distance from the top edge to the first port.
const PORT_GAP := 28.0     # Distance between ports.
const SOCKET := Vector2(10.0, 20.0)
const PLUG := Vector2(15.0, 16.0)

var _ports: int = 0
var _chips: Array = []
var _accent: Color = Color(0.6, 0.6, 0.7)


func setup(ports: int, chips: Array, accent: Color) -> void:
	_ports = ports
	_chips = chips
	_accent = accent
	queue_redraw()


func _draw() -> void:
	for i in range(_ports):
		var y := FIRST_Y + i * PORT_GAP
		# Socket cut into the frame.
		var socket := Rect2(Vector2(-2.0, y), SOCKET)
		draw_rect(socket, Color(0.03, 0.03, 0.05, 1.0))
		draw_rect(socket, _accent.darkened(0.2), false, 1.5)
		if i >= _chips.size():
			# Empty: the two contacts inside the socket.
			draw_rect(Rect2(Vector2(1.0, y + 5.0), Vector2(4.0, 3.0)), Color(0.35, 0.35, 0.4))
			draw_rect(Rect2(Vector2(1.0, y + 12.0), Vector2(4.0, 3.0)), Color(0.35, 0.35, 0.4))
			continue
		var chip: Chip = _chips[i]
		# Metal connector going into the socket.
		draw_rect(Rect2(Vector2(-3.0, y + 4.0), Vector2(9.0, 12.0)), Color(0.78, 0.8, 0.85))
		draw_rect(Rect2(Vector2(1.0, y + 7.0), Vector2(3.0, 2.0)), Color(0.35, 0.35, 0.4))
		draw_rect(Rect2(Vector2(1.0, y + 11.0), Vector2(3.0, 2.0)), Color(0.35, 0.35, 0.4))
		# Chip body outside the card.
		var body := Rect2(Vector2(-3.0 - PLUG.x, y + (SOCKET.y - PLUG.y) / 2.0), PLUG)
		draw_rect(body, chip.color.darkened(0.35))
		draw_rect(body, chip.color.lightened(0.25), false, 1.5)
		draw_circle(body.get_center(), 3.0, chip.color.lightened(0.4))
