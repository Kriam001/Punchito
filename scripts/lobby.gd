extends Node2D

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const BACKGROUND_SCENE := preload("res://scenes/ui/arena_background.tscn")


func _ready() -> void:
	AudioManager.play_music("menu")
	_build_ui()


func _build_ui() -> void:
	add_child(BACKGROUND_SCENE.instantiate())

	var center := CenterContainer.new()
	center.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "Where to next?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4, 1.0))
	title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(title)

	# Run summary: screws, HP and deck size.
	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 28)
	vbox.add_child(stats)
	var hp_text := "Full" if GameState.player_hp < 0 else str(GameState.player_hp)
	stats.add_child(_stat_label("Screws", str(GameState.screws), Color(1.0, 0.85, 0.2)))
	stats.add_child(_stat_label("HP", hp_text, Color(1.0, 0.4, 0.45)))
	stats.add_child(_stat_label("Deck", str(GameState.deck_card_scenes.size()), Color(0.5, 0.8, 1.0)))

	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 8)
	vbox.add_child(sep)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	vbox.add_child(buttons)

	var shop_btn := Button.new()
	shop_btn.text = "Go to Shop"
	shop_btn.custom_minimum_size = Vector2(190, 60)
	shop_btn.add_theme_font_size_override("font_size", 20)
	shop_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/shop.tscn"))
	buttons.add_child(shop_btn)

	var combat_btn := Button.new()
	combat_btn.text = "Next Combat"
	combat_btn.theme_type_variation = &"GoButton"
	combat_btn.custom_minimum_size = Vector2(190, 60)
	combat_btn.add_theme_font_size_override("font_size", 20)
	combat_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/combat_ui.tscn"))
	buttons.add_child(combat_btn)


func _stat_label(caption: String, value: String, color: Color) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	var v := Label.new()
	v.text = value
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_theme_font_size_override("font_size", 26)
	v.add_theme_color_override("font_color", color)
	v.add_theme_constant_override("outline_size", 4)
	box.add_child(v)
	var c := Label.new()
	c.text = caption.to_upper()
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_theme_font_size_override("font_size", 11)
	c.add_theme_color_override("font_color", Color(0.65, 0.7, 0.8))
	box.add_child(c)
	return box
