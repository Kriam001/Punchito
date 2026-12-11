extends Control
class_name StaggerBar

# Thin meter under the enemy's weakness icons (Enemy._build_weakness_badges).
# Each weakness combo fills one segment (Enemy.stagger_per_combo); when it is
# full the enemy is stunned. Segment lines show how many combos it takes.

const BG_COL := Color(0.08, 0.08, 0.1, 0.9)
const FILL_COL := Color(1.0, 0.72, 0.2, 1.0)
const FULL_COL := Color(1.0, 0.9, 0.35, 1.0)
const LINE_COL := Color(0.0, 0.0, 0.0, 0.85)

var value: float = 0.0:      # 0..1
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()
var step: float = 0.5:       # fraction filled by one combo (draws the segment lines)
	set(v):
		step = v
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, BG_COL)
	if value > 0.0:
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * value, size.y)), FULL_COL if value >= 1.0 else FILL_COL)
	if step > 0.0 and step < 1.0:
		var x := step
		while x < 0.999:
			draw_line(Vector2(size.x * x, 0), Vector2(size.x * x, size.y), LINE_COL, 2.0)
			x += step
	draw_rect(r, Color(1, 1, 1, 0.35), false, 1.0)
