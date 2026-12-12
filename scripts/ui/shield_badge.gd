extends Control
class_name ShieldBadge

# Shield of the player or the enemy: a shield with the amount inside, stuck to
# the right end of the health bar. Hidden at 0. There is no cap on the shield.
# While there is shield, the health bar turns blue too (UIHelper.set_bar_shielded).

const SIZE := Vector2(28.0, 32.0)
const FILL := Color(0.16, 0.42, 0.85)
const FILL_TOP := Color(0.32, 0.62, 1.0)
const BORDER := Color(0.7, 0.88, 1.0)

var amount: int = 0
var _pop: Tween


func _init() -> void:
	custom_minimum_size = SIZE
	size = SIZE
	pivot_offset = SIZE / 2.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


# Shows the amount; a short pop when it changes while visible.
func set_amount(value: int) -> void:
	var old := amount
	amount = maxi(value, 0)
	visible = amount > 0
	queue_redraw()
	if visible and old != amount and is_inside_tree():
		if _pop and _pop.is_running():
			_pop.kill()
		scale = Vector2(1.25, 1.25)
		_pop = create_tween()
		_pop.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _shield_points(inset: float) -> PackedVector2Array:
	var w := size.x
	var h := size.y
	var pts := PackedVector2Array()
	# Flat top with rounded shoulders, straight sides, curved sides down to the point.
	pts.append(Vector2(w * 0.5, inset + 1.0))
	pts.append(Vector2(w - inset - 3.0, inset + 3.0))
	pts.append(Vector2(w - inset, inset + 5.0))
	pts.append(Vector2(w - inset, h * 0.45))
	for i in range(1, 6):
		var t := i / 6.0
		pts.append(Vector2(lerpf(w - inset, w * 0.5, t), lerpf(h * 0.45, h - inset, t * t * 0.6 + t * 0.4)))
	pts.append(Vector2(w * 0.5, h - inset))
	for i in range(5, 0, -1):
		var t := i / 6.0
		pts.append(Vector2(lerpf(inset, w * 0.5, t), lerpf(h * 0.45, h - inset, t * t * 0.6 + t * 0.4)))
	pts.append(Vector2(inset, h * 0.45))
	pts.append(Vector2(inset, inset + 5.0))
	pts.append(Vector2(inset + 3.0, inset + 3.0))
	return pts


func _draw() -> void:
	if amount <= 0:
		return
	# Soft shadow, border, then the blue body with a lighter top half.
	var shadow := _shield_points(0.0)
	var shadow_moved := PackedVector2Array()
	for p in shadow:
		shadow_moved.append(p + Vector2(0, 2))
	draw_colored_polygon(shadow_moved, Color(0, 0, 0, 0.45))
	draw_colored_polygon(_shield_points(0.0), BORDER)
	var body := _shield_points(2.0)
	var cols := PackedColorArray()
	for p in body:
		cols.append(FILL_TOP.lerp(FILL, clampf(p.y / size.y, 0.0, 1.0)))
	draw_polygon(body, cols)

	var font := get_theme_default_font()
	var text := str(amount)
	var fs := 14 if text.length() < 3 else 11
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pos := Vector2((size.x - tw) / 2.0, size.y * 0.42 + fs * 0.36)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0.02, 0.08, 0.2, 0.95))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
