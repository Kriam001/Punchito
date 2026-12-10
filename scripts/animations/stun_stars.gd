extends Node2D
class_name StunStars

# Little stars spinning around a fighter's head while it is Stunned.
# Child of the fighter; follows its sprite every frame (it moves when it attacks
# or gets hit). StunnedStatus creates it and frees it when the status ends.

const STAR_COUNT := 5
const SPEED := 2.6            # radians per second
const COL := Color(1.0, 0.88, 0.3, 1.0)
const HEAD_HEIGHT := 0.14     # where the head is, as a fraction of the sprite's height from the top

var sprite: Sprite2D
var _t := 0.0
var _radius := 40.0


func _ready() -> void:
	z_index = CombatFX.FX_Z
	z_as_relative = false
	_follow()


func _process(delta: float) -> void:
	_t += delta
	_follow()
	queue_redraw()


func _follow() -> void:
	if not is_instance_valid(sprite):
		return
	var r := CombatFX.sprite_rect(sprite)
	_radius = clampf(r.size.x * 0.28, 26.0, 60.0)
	global_position = Vector2(r.get_center().x, r.position.y + r.size.y * HEAD_HEIGHT)


func _draw() -> void:
	var ry := _radius * 0.32
	# Faint ring so the orbit reads as one effect.
	var pts := PackedVector2Array()
	for k in 33:
		var a := TAU * k / 32.0
		pts.append(Vector2(cos(a) * _radius, sin(a) * ry))
	draw_polyline(pts, Color(COL, 0.22), 1.5, true)
	# Stars behind the head first (smaller, dimmer), then the ones in front.
	var order: Array = []
	for i in STAR_COUNT:
		var a := _t * SPEED + TAU * i / STAR_COUNT
		order.append(a)
	order.sort_custom(func(a, b): return sin(a) < sin(b))
	for a in order:
		var depth := (sin(a) + 1.0) * 0.5          # 0 = back, 1 = front
		var pos := Vector2(cos(a) * _radius, sin(a) * ry)
		var size := lerpf(5.0, 9.0, depth)
		var alpha := lerpf(0.45, 1.0, depth)
		draw_circle(pos, size * 1.6, Color(COL, 0.18 * alpha))
		_star(pos, size, a * 0.8, Color(COL, alpha))
		_star(pos, size * 0.45, a * 0.8, Color(1, 1, 1, alpha))


func _star(c: Vector2, r: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var rr := r if k % 2 == 0 else r * 0.45
		var a := rot + TAU * k / 10.0 - PI / 2.0
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)
