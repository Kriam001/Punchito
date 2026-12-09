extends Node2D

# Rest area map node: Punchito recharges and recovers REST_HEAL_PERCENT of his
# max HP once, then goes back to the map.

const BACKGROUND_SCENE := preload("res://scenes/ui/arena_background.tscn")
const PLAYER_TEXTURE := preload("res://sprites/Punchito_player.png")
const INK_SHADER := preload("res://shaders/ink_sprite.gdshader")

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const ACCENT := Color(0.55, 1.0, 0.35)

var _hp_label: Label
var _hp_bar: ProgressBar
var _info_label: Label
var _rest_button: Button
var _continue_button: Button
var _sprite: Sprite2D


func _ready() -> void:
	AudioManager.play_music("menu")
	add_child(BACKGROUND_SCENE.instantiate())

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.6)
	dim.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title := _label("Rest Area", 44, Color(1.0, 0.8, 0.4))
	title.position = Vector2(0, 50)
	title.size = Vector2(VIEWPORT_W, 60)
	add_child(title)

	var subtitle := _label("Punchito plugs in and recharges.", 18, Color(0.7, 0.76, 0.88))
	subtitle.position = Vector2(0, 108)
	subtitle.size = Vector2(VIEWPORT_W, 30)
	add_child(subtitle)

	_build_punchito()

	_hp_bar = ProgressBar.new()
	_hp_bar.max_value = GameState.get_player_max_hp()
	_hp_bar.value = GameState.get_player_hp()
	_hp_bar.show_percentage = false
	_hp_bar.position = Vector2((VIEWPORT_W - 360) / 2.0, 440)
	_hp_bar.size = Vector2(360, 22)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.09, 0.14)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0, 0.4, 0.45)
	fill.set_corner_radius_all(6)
	_hp_bar.add_theme_stylebox_override("background", bg)
	_hp_bar.add_theme_stylebox_override("fill", fill)
	add_child(_hp_bar)

	_hp_label = _label("", 24, Color(1.0, 0.4, 0.45))
	_hp_label.position = Vector2(0, 466)
	_hp_label.size = Vector2(VIEWPORT_W, 34)
	add_child(_hp_label)
	_update_hp_label(GameState.get_player_hp())

	_info_label = _label("", 18, ACCENT)
	_info_label.position = Vector2(0, 504)
	_info_label.size = Vector2(VIEWPORT_W, 28)
	add_child(_info_label)

	var heal := _heal_amount()
	_rest_button = _button("Recharge  (+%d HP)" % heal if heal > 0 else "Already at full HP")
	_rest_button.position = Vector2((VIEWPORT_W - 320) / 2.0, 548)
	_rest_button.pressed.connect(_on_rest_pressed)
	add_child(_rest_button)

	_continue_button = _button("Continue")
	_continue_button.position = _rest_button.position
	_continue_button.visible = false
	_continue_button.pressed.connect(_on_continue_pressed)
	add_child(_continue_button)

	if heal <= 0:
		_rest_button.visible = false
		_continue_button.visible = true
		_info_label.text = "Already at full HP."


func _heal_amount() -> int:
	var max_hp := GameState.get_player_max_hp()
	var amount := roundi(max_hp * GameState.REST_HEAL_PERCENT / 100.0)
	return mini(amount, max_hp - GameState.get_player_hp())


func _build_punchito() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = PLAYER_TEXTURE
	_sprite.position = Vector2(VIEWPORT_W / 2.0, 290)
	_sprite.scale = Vector2(0.42, 0.42 * 1.22)
	var mat := ShaderMaterial.new()
	mat.shader = INK_SHADER
	mat.set_shader_parameter("ink_color", Color(0.88, 0.97, 1, 1))
	mat.set_shader_parameter("keep_original_hue", false)
	mat.set_shader_parameter("glow_color", Color(0.3, 0.8, 1, 1))
	mat.set_shader_parameter("glow_radius", 4.0)
	mat.set_shader_parameter("glow_strength", 0.9)
	mat.set_shader_parameter("ink_threshold", 0.15)
	_sprite.material = mat
	add_child(_sprite)
	var idle := _sprite.create_tween().set_loops()
	idle.tween_property(_sprite, "position:y", 284.0, 0.8).set_trans(Tween.TRANS_SINE)
	idle.tween_property(_sprite, "position:y", 290.0, 0.8).set_trans(Tween.TRANS_SINE)


func _on_rest_pressed() -> void:
	_rest_button.disabled = true
	var before := GameState.get_player_hp()
	var healed := GameState.heal_player(_heal_amount())
	AudioManager.play_sfx("empower", 0.0, 1.1)
	# Green charge glow on Punchito.
	var mat := _sprite.material as ShaderMaterial
	mat.set_shader_parameter("glow_color", ACCENT)
	var tween := create_tween().set_parallel()
	tween.tween_property(_hp_bar, "value", float(GameState.player_hp), 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_method(func(v: float): _update_hp_label(roundi(v)), float(before), float(GameState.player_hp), 0.8)
	await tween.finished
	mat.set_shader_parameter("glow_color", Color(0.3, 0.8, 1, 1))
	_info_label.text = "+%d HP recovered" % healed
	_rest_button.visible = false
	_continue_button.visible = true


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/map.tscn")


func _update_hp_label(hp: int) -> void:
	_hp_label.text = "HP %d / %d" % [hp, GameState.get_player_max_hp()]


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 5)
	return l


func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.size = Vector2(320, 56)
	b.add_theme_font_size_override("font_size", 22)
	return b
