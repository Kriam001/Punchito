extends Node2D

# Character select: shown at the start of every run (the map sends the player
# here while GameState.selected_character is empty). One panel per character
# with its HP, slots and passive; picking one starts the run on the map.

const BACKGROUND_SCENE := preload("res://scenes/ui/arena_background.tscn")
const PLAYER_TEXTURE := preload("res://sprites/Punchito_player.png")
const INK_SHADER := preload("res://shaders/ink_sprite.gdshader")

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const PANEL_W := 340
const PANEL_H := 500
const PANEL_GAP := 40
const PANEL_Y := 130

var SLOT_COLORS := {
	Types.CardSlotType.ARM: Color(1.0, 0.6, 0.1),
	Types.CardSlotType.LEG: Color(0.4, 0.95, 0.8),
	Types.CardSlotType.HEAD: Color(0.35, 0.55, 1.0),
	Types.CardSlotType.ACCESORY: Color(1.0, 0.2, 0.2),
	Types.CardSlotType.NOTHING: Color(0.55, 0.58, 0.66),
}


func _ready() -> void:
	AudioManager.play_music("menu")
	add_child(BACKGROUND_SCENE.instantiate())

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.6)
	dim.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title := _label("Choose your robot", 44, Color(1.0, 0.8, 0.4))
	title.position = Vector2(0, 40)
	title.size = Vector2(VIEWPORT_W, 60)
	add_child(title)

	var ids: Array = Characters.ORDER
	var total_w: int = ids.size() * PANEL_W + (ids.size() - 1) * PANEL_GAP
	var x: float = (VIEWPORT_W - total_w) / 2.0
	for id in ids:
		_build_panel(id, Vector2(x, PANEL_Y))
		x += PANEL_W + PANEL_GAP


func _build_panel(id: String, pos: Vector2) -> void:
	var data: Dictionary = Characters.get_data(id)

	var panel := Panel.new()
	panel.position = pos
	panel.size = Vector2(PANEL_W, PANEL_H)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.07, 0.11, 0.92)
	style.border_color = data.glow_color
	style.set_border_width_all(3)
	style.set_corner_radius_all(14)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var name_label := _label(data.name, 32, data.glow_color)
	name_label.position = Vector2(0, 14)
	name_label.size = Vector2(PANEL_W, 44)
	panel.add_child(name_label)

	# Robot sprite tinted with the character's colours, gently bobbing.
	var sprite := Sprite2D.new()
	sprite.texture = PLAYER_TEXTURE
	sprite.position = Vector2(PANEL_W / 2.0, 150)
	sprite.scale = Vector2(0.28, 0.28 * 1.22)
	var mat := ShaderMaterial.new()
	mat.shader = INK_SHADER
	mat.set_shader_parameter("ink_color", data.ink_color)
	mat.set_shader_parameter("keep_original_hue", false)
	mat.set_shader_parameter("glow_color", data.glow_color)
	mat.set_shader_parameter("glow_radius", 4.0)
	mat.set_shader_parameter("glow_strength", 0.9)
	mat.set_shader_parameter("ink_threshold", 0.15)
	sprite.material = mat
	panel.add_child(sprite)
	var idle := sprite.create_tween().set_loops()
	idle.tween_property(sprite, "position:y", 144.0, 0.8).set_trans(Tween.TRANS_SINE)
	idle.tween_property(sprite, "position:y", 150.0, 0.8).set_trans(Tween.TRANS_SINE)

	var hp := _label("HP %d" % data.max_hp, 24, Color(1.0, 0.4, 0.45))
	hp.position = Vector2(0, 250)
	hp.size = Vector2(PANEL_W, 32)
	panel.add_child(hp)

	_build_slots(panel, data.slots, 292)

	var passive := _label(data.description, 18, Color(0.85, 0.9, 1.0))
	passive.position = Vector2(16, 340)
	passive.size = Vector2(PANEL_W - 32, 70)
	passive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(passive)

	var btn := Button.new()
	btn.text = "Play as %s" % data.name
	btn.position = Vector2((PANEL_W - 240) / 2.0, PANEL_H - 76)
	btn.size = Vector2(240, 56)
	btn.add_theme_font_size_override("font_size", 22)
	btn.pressed.connect(_on_character_picked.bind(id))
	panel.add_child(btn)


# Row of small boxes with the slot types, left to right as in combat.
func _build_slots(panel: Control, slots: Array, y: float) -> void:
	const BOX_W := 84
	const BOX_GAP := 10
	var total: int = slots.size() * BOX_W + (slots.size() - 1) * BOX_GAP
	var x: float = (PANEL_W - total) / 2.0
	for t in slots:
		var box := Panel.new()
		box.position = Vector2(x, y)
		box.size = Vector2(BOX_W, 32)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.1, 0.11, 0.16)
		st.border_color = SLOT_COLORS.get(t, Color.WHITE)
		st.set_border_width_all(2)
		st.set_corner_radius_all(6)
		box.add_theme_stylebox_override("panel", st)
		panel.add_child(box)
		var l := _label(Types.CardSlotType.keys()[t], 14, SLOT_COLORS.get(t, Color.WHITE))
		l.size = box.size
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		box.add_child(l)
		x += BOX_W + BOX_GAP


func _on_character_picked(id: String) -> void:
	GameState.selected_character = id
	get_tree().change_scene_to_file("res://scenes/map.tscn")


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 5)
	return l
