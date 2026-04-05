extends Node2D

const VIEWPORT_W := 1280
const VIEWPORT_H := 720


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.16, 1.0)
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var title := Label.new()
	title.text = "Where to next?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5, 1.0))
	title.position = Vector2(0, 180)
	title.size = Vector2(VIEWPORT_W, 60)
	add_child(title)

	var screws_lbl := Label.new()
	screws_lbl.text = "Screws: %d" % GameState.screws
	screws_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screws_lbl.add_theme_font_size_override("font_size", 22)
	screws_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	screws_lbl.position = Vector2(0, 265)
	screws_lbl.size = Vector2(VIEWPORT_W, 36)
	add_child(screws_lbl)

	var shop_btn := Button.new()
	shop_btn.text = "Go to Shop"
	shop_btn.position = Vector2(420, 360)
	shop_btn.size = Vector2(180, 60)
	shop_btn.add_theme_font_size_override("font_size", 20)
	shop_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/shop.tscn"))
	add_child(shop_btn)

	var combat_btn := Button.new()
	combat_btn.text = "Next Combat"
	combat_btn.position = Vector2(680, 360)
	combat_btn.size = Vector2(180, 60)
	combat_btn.add_theme_font_size_override("font_size", 20)
	combat_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/combat_ui.tscn"))
	add_child(combat_btn)
