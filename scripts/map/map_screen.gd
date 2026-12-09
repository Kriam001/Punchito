extends Node2D

# Run map: columns of nodes from left (start) to right (boss).
# The player clicks a reachable node and Punchito hops there, then the
# matching scene loads (combat, veteran fight, shop, rest area or the boss fight).

const BACKGROUND_SCENE := preload("res://scenes/ui/arena_background.tscn")
const PLAYER_TEXTURE := preload("res://sprites/Punchito_player.png")
const INK_SHADER := preload("res://shaders/ink_sprite.gdshader")

const START_POS := Vector2(60, 380)
const TOKEN_SCALE := 0.19
const TOKEN_OFFSET := Vector2(0, -62)   # Token stands just above the node.
const HOP_LENGTH := 70.0                # Pixels travelled per hop.
const HOP_HEIGHT := 22.0
const HOP_TIME := 0.22                  # Seconds per hop.

const COLOR_LOCKED := Color(0.35, 0.4, 0.52)
const COLOR_AVAILABLE := Color(1.0, 0.72, 0.25)
const COLOR_VISITED := Color(0.45, 0.85, 1.0)
const COLOR_BOSS := Color(1.0, 0.3, 0.35)

var _edges: EdgeLayer
var _node_views: Dictionary = {}   # id -> MapNodeView
var _token: Node2D
var _moving := false
# View-only copy opened from the corner map button: no travelling, no music change.
var read_only := false
var _last_hop := -1


func _ready() -> void:
	# A new run starts by choosing a character.
	if not read_only and GameState.selected_character.is_empty():
		get_tree().change_scene_to_file.call_deferred("res://scenes/character_select.tscn")
		return
	if not read_only:
		AudioManager.play_music("menu")
	GameState.ensure_map()
	add_child(BACKGROUND_SCENE.instantiate())

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.55)
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	_build_header()

	_edges = EdgeLayer.new()
	add_child(_edges)

	var available := GameState.get_available_nodes()
	for node in GameState.map_nodes:
		var view := MapNodeView.new()
		view.node_id = node.id
		view.node_type = node.type
		view.enemy_name = GameState.get_node_enemy_name(node)
		view.position = node.pos - view.size / 2.0
		if node.id == GameState.map_current:
			view.state = MapNodeView.State.CURRENT
		elif GameState.map_visited.has(node.id):
			view.state = MapNodeView.State.VISITED
		elif available.has(node.id):
			view.state = MapNodeView.State.AVAILABLE
		else:
			view.state = MapNodeView.State.LOCKED
		view.interactive = not read_only
		view.clicked.connect(_on_node_clicked)
		add_child(view)
		_node_views[node.id] = view

	_build_token()


func _build_header() -> void:
	var title := Label.new()
	title.text = "Road to the " + GameState.get_boss_name()
	title.position = Vector2(32, 18)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))
	title.add_theme_constant_override("outline_size", 6)
	add_child(title)

	var hint := Label.new()
	hint.text = "Map view (you can only travel from the map screen)" if read_only else "Click a glowing node to move there"
	hint.position = Vector2(34, 64)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(0.7, 0.76, 0.88))
	add_child(hint)

	var stats := HBoxContainer.new()
	stats.position = Vector2(820, 22)
	stats.add_theme_constant_override("separation", 26)
	add_child(stats)
	var hp_text := "Full" if GameState.player_hp < 0 else str(GameState.player_hp)
	stats.add_child(_stat_label("HP", hp_text, Color(1.0, 0.4, 0.45)))
	stats.add_child(_stat_label("Screws", str(GameState.screws), Color(1.0, 0.85, 0.2)))
	var deck_size := GameState.deck_card_scenes.size()
	stats.add_child(_stat_label("Deck", str(deck_size) if deck_size > 0 else "Starter", Color(0.5, 0.8, 1.0)))


func _stat_label(caption: String, value: String, color: Color) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", -2)
	var v := Label.new()
	v.text = value
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_theme_font_size_override("font_size", 24)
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


func _build_token() -> void:
	_token = Node2D.new()
	add_child(_token)

	var shadow := Sprite2D.new()
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0, 0, 0, 0.6), Color(0, 0, 0, 0)])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1, 0.5)
	gtex.width = 64
	gtex.height = 64
	shadow.texture = gtex
	shadow.scale = Vector2(1.0, 0.25)
	shadow.position = Vector2(0, 44)
	shadow.name = "Shadow"
	_token.add_child(shadow)

	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = PLAYER_TEXTURE
	sprite.scale = Vector2(TOKEN_SCALE, TOKEN_SCALE * 1.22)
	var mat := ShaderMaterial.new()
	mat.shader = INK_SHADER
	mat.set_shader_parameter("ink_color", Color(0.88, 0.97, 1, 1))
	mat.set_shader_parameter("keep_original_hue", false)
	mat.set_shader_parameter("glow_color", Color(0.3, 0.8, 1, 1))
	mat.set_shader_parameter("glow_radius", 4.0)
	mat.set_shader_parameter("glow_strength", 0.9)
	mat.set_shader_parameter("ink_threshold", 0.15)
	sprite.material = mat
	_token.add_child(sprite)

	_token.position = _token_target(GameState.map_current)

	# Gentle idle bob while waiting for the player to choose.
	var idle := sprite.create_tween().set_loops()
	idle.tween_property(sprite, "position:y", -4.0, 0.6).set_trans(Tween.TRANS_SINE)
	idle.tween_property(sprite, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)


func _token_target(node_id: int) -> Vector2:
	if node_id < 0:
		return START_POS
	return GameState.map_nodes[node_id].pos + TOKEN_OFFSET


func _on_node_clicked(node_id: int) -> void:
	if _moving or read_only:
		return
	if not GameState.get_available_nodes().has(node_id):
		return
	_moving = true
	for id in _node_views:
		_node_views[id].interactive = false
	_node_views[node_id].state = MapNodeView.State.CURRENT
	_edges.travel_to = node_id
	await _hop_to(_token_target(node_id))
	await get_tree().create_timer(0.35).timeout
	GameState.enter_map_node(node_id)
	match GameState.map_nodes[node_id].type:
		"shop":
			get_tree().change_scene_to_file("res://scenes/shop.tscn")
		"rest":
			get_tree().change_scene_to_file("res://scenes/rest.tscn")
		_:
			get_tree().change_scene_to_file("res://scenes/combat_ui.tscn")


# Moves the token to `target` in a series of small hops with a squash and wobble.
func _hop_to(target: Vector2) -> void:
	var from := _token.position
	var hops: int = maxi(2, ceili(from.distance_to(target) / HOP_LENGTH))
	var sprite: Sprite2D = _token.get_node("Sprite")
	sprite.flip_h = target.x < from.x
	var duration := hops * HOP_TIME
	_last_hop = -1
	var tween := create_tween()
	tween.tween_method(_hop_step.bind(from, target, hops), 0.0, 1.0, duration)
	await tween.finished
	_token.rotation = 0.0
	_token.get_node("Shadow").position.y = 44
	# Landing squash.
	var land := create_tween()
	land.tween_property(_token, "scale", Vector2(1.15, 0.85), 0.07)
	land.tween_property(_token, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)
	await land.finished


func _hop_step(t: float, from: Vector2, target: Vector2, hops: int) -> void:
	var f := t * hops
	var hop_i := mini(int(f), hops - 1)
	var local := f - hop_i
	var lift := sin(local * PI)
	_token.position = from.lerp(target, t) + Vector2(0, -lift * HOP_HEIGHT)
	_token.rotation = sin(local * TAU) * 0.12
	# The shadow stays on the ground while Punchito is in the air.
	_token.get_node("Shadow").position.y = 44 + lift * HOP_HEIGHT
	if hop_i != _last_hop:
		_last_hop = hop_i
		AudioManager.play_sfx("card_place", -4.0, 1.25)


# ── Edges between nodes ───────────────────────────────────────────────────────
class EdgeLayer extends Node2D:
	var travel_to: int = -1:
		set(v):
			travel_to = v
			queue_redraw()
	var _time := 0.0

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		var available := GameState.get_available_nodes()
		var cur := GameState.map_current
		# Dotted lead-in from the start position to column 0.
		for n in GameState.map_nodes:
			if n.col == 0:
				_edge(START_POS + Vector2(18, 0), n.pos, cur < 0, GameState.map_visited.has(n.id), n.id == travel_to)
		for n in GameState.map_nodes:
			for next_id in n.next:
				var walked: bool = GameState.map_visited.has(n.id) and GameState.map_visited.has(next_id)
				var open: bool = n.id == cur and available.has(next_id)
				_edge(n.pos, GameState.map_nodes[next_id].pos, open, walked, open and next_id == travel_to)

	func _edge(a: Vector2, b: Vector2, open: bool, walked: bool, chosen: bool) -> void:
		var dir := (b - a).normalized()
		a += dir * 24.0
		b -= dir * 24.0
		var col := Color(0.35, 0.4, 0.52, 0.45)
		var width := 3.0
		if walked or chosen:
			col = Color(0.45, 0.85, 1.0, 0.9)
			width = 4.0
		elif open:
			col = Color(1.0, 0.72, 0.25, 0.65 + 0.3 * sin(_time * 4.0))
			width = 4.0
		# Dashed line.
		var length := a.distance_to(b)
		var dash := 12.0
		var gap := 8.0
		var d := 0.0
		while d < length:
			var e := minf(d + dash, length)
			draw_line(a + dir * d, a + dir * e, col, width, true)
			d += dash + gap


# ── Clickable node ────────────────────────────────────────────────────────────
class MapNodeView extends Control:
	signal clicked(id: int)
	enum State { LOCKED, AVAILABLE, CURRENT, VISITED }

	var node_id: int = -1
	var node_type: String = "combat"
	var enemy_name: String = "Dummy Bot"
	var state: State = State.LOCKED:
		set(v):
			state = v
			queue_redraw()
	var interactive := true
	var _hover := false
	var _time := 0.0

	func _init() -> void:
		size = Vector2(64, 64)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _ready() -> void:
		if node_type == "boss":
			size = Vector2(92, 92)
			position -= Vector2(14, 14)
		pivot_offset = size / 2.0
		mouse_entered.connect(func():
			_hover = true
			if _clickable():
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				scale = Vector2(1.12, 1.12)
			queue_redraw())
		mouse_exited.connect(func():
			_hover = false
			scale = Vector2.ONE
			queue_redraw())
		tooltip_text = {
			"combat": "Combat: " + enemy_name,
			"veteran": "Veteran: " + enemy_name + "\nTougher fight, better rewards",
			"shop": "Shop",
			"rest": "Rest area: recover %d%% HP" % GameState.REST_HEAL_PERCENT,
			"boss": "BOSS: " + enemy_name,
		}[node_type]

	func _clickable() -> bool:
		return interactive and state == State.AVAILABLE

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if _clickable():
				clicked.emit(node_id)

	func _process(delta: float) -> void:
		_time += delta
		if state == State.AVAILABLE:
			queue_redraw()

	func _draw() -> void:
		var c := size / 2.0
		var r := size.x / 2.0 - 4.0
		var accent: Color
		match state:
			State.AVAILABLE: accent = Color(1.0, 0.72, 0.25)
			State.CURRENT, State.VISITED: accent = Color(0.45, 0.85, 1.0)
			_: accent = Color(0.35, 0.4, 0.52)
		if node_type == "boss" and state == State.LOCKED:
			accent = Color(0.75, 0.25, 0.3)
		elif node_type == "boss":
			accent = Color(1.0, 0.3, 0.35)

		# Pulsing halo on reachable nodes.
		if state == State.AVAILABLE:
			var pulse := 0.5 + 0.5 * sin(_time * 4.0 + node_id)
			draw_circle(c, r + 4.0 + pulse * 5.0, Color(accent, 0.18 + 0.15 * pulse))
		draw_circle(c, r, Color(0.05, 0.06, 0.1, 0.95))
		draw_arc(c, r, 0, TAU, 48, accent, 3.0 if state != State.LOCKED else 2.0, true)
		if state == State.CURRENT:
			draw_arc(c, r + 6.0, 0, TAU, 48, Color(accent, 0.6), 2.0, true)

		var icon_col := accent if state != State.LOCKED else Color(accent, 0.75)
		if node_type == "shop":
			icon_col = Color(0.45, 1.0, 0.6) if state != State.LOCKED else Color(0.35, 0.7, 0.45)
		elif node_type == "rest":
			icon_col = Color(0.55, 1.0, 0.35) if state != State.LOCKED else Color(0.4, 0.68, 0.3)
		elif node_type == "veteran":
			icon_col = Color(1.0, 0.5, 0.2) if state != State.LOCKED else Color(0.72, 0.4, 0.22)
		if _hover and _clickable():
			icon_col = Color.WHITE
		match node_type:
			"combat": _draw_fists(c, r * 0.5, icon_col)
			"veteran": _draw_veteran(c, r * 0.5, icon_col)
			"shop": _draw_shop(c, r * 0.5, icon_col)
			"rest": _draw_battery(c, r * 0.5, icon_col)
			"boss": _draw_skull(c, r * 0.55, icon_col)

		if state == State.VISITED:
			draw_circle(c + Vector2(r * 0.7, -r * 0.7), 9.0, Color(0.45, 0.85, 1.0))
			draw_polyline(PackedVector2Array([
				c + Vector2(r * 0.7 - 4, -r * 0.7), c + Vector2(r * 0.7 - 1, -r * 0.7 + 3),
				c + Vector2(r * 0.7 + 4, -r * 0.7 - 3)]), Color(0.05, 0.06, 0.1), 2.0, true)

	# Two crossed fists (simple diagonal bars with round knuckles).
	func _draw_fists(c: Vector2, s: float, col: Color) -> void:
		for sgn: float in [-1.0, 1.0]:
			var a := c + Vector2(-s * sgn, s)
			var b := c + Vector2(s * 0.7 * sgn, -s * 0.7)
			draw_line(a, b, col, s * 0.35, true)
			draw_circle(b, s * 0.38, col)

	# Crossed fists under a chevron rank badge (a veteran opponent).
	func _draw_veteran(c: Vector2, s: float, col: Color) -> void:
		_draw_fists(c + Vector2(0, s * 0.3), s * 0.8, col)
		for i in range(2):
			var y := -s * 0.95 + i * s * 0.38
			draw_polyline(PackedVector2Array([
				c + Vector2(-s * 0.55, y), c + Vector2(0, y - s * 0.32), c + Vector2(s * 0.55, y)]),
				col, s * 0.2, true)

	# Charging battery: Punchito recharges at a rest area.
	func _draw_battery(c: Vector2, s: float, col: Color) -> void:
		var body := Rect2(c + Vector2(-s * 0.6, -s * 0.95), Vector2(s * 1.2, s * 1.9))
		draw_rect(Rect2(c + Vector2(-s * 0.25, -s * 1.15), Vector2(s * 0.5, s * 0.22)), col)
		draw_rect(body, col, false, s * 0.18)
		# Lightning bolt inside.
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(s * 0.12, -s * 0.7), c + Vector2(-s * 0.32, s * 0.1), c + Vector2(-s * 0.02, s * 0.1),
			c + Vector2(-s * 0.12, s * 0.7), c + Vector2(s * 0.32, -s * 0.1), c + Vector2(s * 0.02, -s * 0.1)]), col)

	# Dollar sign (the shop sells cards and chips for screws).
	func _draw_shop(c: Vector2, s: float, col: Color) -> void:
		var font := ThemeDB.fallback_font
		var fs := int(s * 2.6)
		var w := font.get_string_size("$", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, c + Vector2(-w / 2.0, fs * 0.36), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

	# Skull: round head, jaw, two eye holes.
	func _draw_skull(c: Vector2, s: float, col: Color) -> void:
		var dark := Color(0.05, 0.06, 0.1)
		draw_circle(c + Vector2(0, -s * 0.15), s * 0.85, col)
		draw_rect(Rect2(c + Vector2(-s * 0.5, s * 0.35), Vector2(s, s * 0.55)), col)
		draw_circle(c + Vector2(-s * 0.35, -s * 0.15), s * 0.24, dark)
		draw_circle(c + Vector2(s * 0.35, -s * 0.15), s * 0.24, dark)
		for i in range(3):
			var x := -s * 0.3 + i * s * 0.3
			draw_line(c + Vector2(x, s * 0.45), c + Vector2(x, s * 0.9), dark, 2.0)
