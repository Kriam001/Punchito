extends Node2D
class_name ChargeAura

# Energy gathering into a fighter while it charges an action: streaks of light
# fly in from all around and sink into it, with a soft pulsing glow at its core.
# Child of the fighter; follows its sprite. Enemy.set_charge_fx(true/false)
# creates and frees it (it lives between the charging turn and the hit).

const COL := Color(1.0, 0.85, 0.25, 1.0)
const RATE := 34.0            # streaks per second
const LIFE := 0.75            # seconds a streak takes to arrive

var sprite: Sprite2D
var _t := 0.0
var _spawn_acc := 0.0
var _radius := 120.0
var _streaks: Array = []      # [angle, age, length, start_radius]


func _ready() -> void:
	z_index = CombatFX.FX_Z
	z_as_relative = false
	material = CombatFX._additive()
	_follow()


func _process(delta: float) -> void:
	_t += delta
	_follow()
	_spawn_acc += delta * RATE
	while _spawn_acc >= 1.0:
		_spawn_acc -= 1.0
		_streaks.append([randf() * TAU, 0.0, randf_range(10.0, 22.0), _radius * randf_range(0.85, 1.2)])
	for s in _streaks:
		s[1] += delta
	_streaks = _streaks.filter(func(s): return s[1] < LIFE)
	queue_redraw()


func _follow() -> void:
	if not is_instance_valid(sprite):
		return
	var r := CombatFX.sprite_rect(sprite)
	_radius = clampf(maxf(r.size.x, r.size.y) * 0.55, 90.0, 170.0)
	global_position = r.get_center()


func _draw() -> void:
	# Core glow, pulsing.
	var pulse := 0.5 + 0.5 * sin(_t * 6.0)
	draw_circle(Vector2.ZERO, _radius * 0.38, Color(COL, 0.06 + 0.05 * pulse))
	draw_circle(Vector2.ZERO, _radius * 0.2, Color(COL, 0.08 + 0.06 * pulse))
	for s in _streaks:
		var p: float = s[1] / LIFE
		var eased := p * p                       # speeds up as it gets closer
		var dist: float = lerpf(s[3], 8.0, eased)
		var dir := Vector2(cos(float(s[0])), sin(float(s[0])))
		var head: Vector2 = dir * dist
		var tail: Vector2 = dir * (dist + float(s[2]) * (0.6 + eased))
		var alpha := minf(p * 4.0, 1.0) * (1.0 - p * 0.4)
		draw_line(tail, head, Color(COL, 0.55 * alpha), 3.0, true)
		draw_circle(head, 2.2, Color(1, 1, 1, 0.9 * alpha))
