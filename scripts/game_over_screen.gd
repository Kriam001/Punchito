extends CanvasLayer
class_name GameOverScreen

const VIEWPORT_W := 1280
const VIEWPORT_H := 720


func _ready() -> void:
	layer = 20
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.01, 0.02, 0.9)
	bg.position = Vector2.ZERO
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var title := Label.new()
	title.text = "GAME OVER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(1.0, 0.25, 0.3, 1.0))
	title.add_theme_color_override("font_outline_color", Color(0.3, 0.0, 0.05, 1.0))
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(0, 200)
	title.size = Vector2(VIEWPORT_W, 90)
	add_child(title)

	var btn := Button.new()
	btn.text = "Restart"
	btn.theme_type_variation = &"GoButton"
	btn.position = Vector2((VIEWPORT_W - 200) / 2, 390)
	btn.size = Vector2(200, 60)
	btn.add_theme_font_size_override("font_size", 22)
	btn.pressed.connect(_on_restart_pressed)
	add_child(btn)


func _on_restart_pressed() -> void:
	GameState.reset()
	get_tree().change_scene_to_file("res://scenes/combat_ui.tscn")
