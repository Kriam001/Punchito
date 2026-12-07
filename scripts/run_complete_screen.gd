extends CanvasLayer
class_name RunCompleteScreen

# Shown after beating the boss at the end of the map. Starts a fresh run.

const VIEWPORT_W := 1280
const VIEWPORT_H := 720


func _ready() -> void:
	layer = 20
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.03, 0.05, 0.92)
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var title := Label.new()
	title.text = "RUN COMPLETE!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3))
	title.add_theme_color_override("font_outline_color", Color(0.3, 0.15, 0.0))
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(0, 190)
	title.size = Vector2(VIEWPORT_W, 90)
	add_child(title)

	var sub := Label.new()
	sub.text = "The Hacker is down. Punchito rules the ring."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
	sub.position = Vector2(0, 295)
	sub.size = Vector2(VIEWPORT_W, 40)
	add_child(sub)

	var btn := Button.new()
	btn.text = "New Run"
	btn.theme_type_variation = &"GoButton"
	btn.position = Vector2((VIEWPORT_W - 200) / 2.0, 390)
	btn.size = Vector2(200, 60)
	btn.add_theme_font_size_override("font_size", 22)
	btn.pressed.connect(_on_new_run_pressed)
	add_child(btn)


func _on_new_run_pressed() -> void:
	GameState.reset()
	get_tree().change_scene_to_file("res://scenes/map.tscn")
