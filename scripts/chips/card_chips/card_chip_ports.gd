extends Control
class_name CardChipPorts

# Chip ports on a card's left edge, from the top-left corner downwards, like USB
# ports. Empty ports are dark sockets; a plugged chip is a USB flash drive in the
# chip's colour (ChipIcon, Kind.USB) sticking out of the edge, its connector in
# the socket. Built by Card._build_card_visuals(); the origin is the card's
# top-left corner.

const FIRST_Y := 12.0      # Distance from the top edge to the first port.
const PORT_GAP := 25.0     # Distance between ports.
const SOCKET := Vector2(10.0, 14.0)    # sized for the drive's connector, not the whole drive
const SOCKET_X := -2.0
const DRIVE := Vector2(40.0, 19.0)   # the USB drive (ChipIcon), connector included
# The drive is pushed into the socket: its body (left 72 %) ends just short of the socket's
# right side and covers its left side, which gives it some depth; the connector
# is inside, hidden.
const DRIVE_X := SOCKET_X + SOCKET.x - DRIVE.x * 0.72 - 3.0
const ROW_H := 22.0                  # height of one port row (the drive is centred in it)

var _ports: int = 0
var _chips: Array = []
var _accent: Color = Color(0.6, 0.6, 0.7)


func setup(ports: int, chips: Array, accent: Color) -> void:
	_ports = ports
	_chips = chips
	_accent = accent
	for c in get_children():
		c.queue_free()
	for i in range(mini(_ports, _chips.size())):
		var drive := ChipIcon.make(_chips[i], DRIVE)
		drive.plugged = true
		drive.position = Vector2(DRIVE_X, FIRST_Y + i * PORT_GAP + (ROW_H - DRIVE.y) / 2.0)
		add_child(drive)
	queue_redraw()


func _draw() -> void:
	for i in range(_ports):
		var y := FIRST_Y + i * PORT_GAP
		# Socket cut into the frame.
		var socket := Rect2(Vector2(SOCKET_X, y + (ROW_H - SOCKET.y) / 2.0), SOCKET)
		draw_rect(socket, Color(0.03, 0.03, 0.05, 1.0))
		draw_rect(socket, _accent.darkened(0.2), false, 1.5)
		if i < _chips.size():
			# The drive's silver connector shows in the gap between its body and
			# the socket's right side.
			var body_end := DRIVE_X + DRIVE.x * 0.72
			draw_rect(Rect2(Vector2(body_end, socket.position.y + 3.0),
				Vector2(socket.end.x - 1.5 - body_end, SOCKET.y - 6.0)), ChipIcon.METAL)
		if i >= _chips.size():
			# Empty: the contact tongue inside the socket.
			draw_rect(Rect2(socket.position + Vector2(3.0, 2.5), Vector2(2.5, SOCKET.y - 5.0)), Color(0.35, 0.35, 0.4))
			continue
