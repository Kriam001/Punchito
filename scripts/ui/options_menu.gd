extends CanvasLayer

# Buttons in the top-right corner, available in every scene:
#   [map]   shows the run map (view only) at any moment of the run.
#   [deck]  opens the deck viewer (scrollable list of the current deck).
#   [gear]  opens the Options panel (currently: audio volumes).
# Autoloaded as "OptionsMenu"; volumes are stored by AudioManager.

const BUTTON_SIZE := 40.0
const MARGIN := 8.0
const BUTTON_GAP := 6.0
const PANEL_WIDTH := 290.0
const ACCENT := Color(1.0, 0.72, 0.25)

var _root: Control
var _gear_button: Button
var _deck_button: Button
var _blocker: Control
var _panel: PanelContainer
var _music_slider: HSlider
var _sfx_slider: HSlider
var _music_value: Label
var _sfx_value: Label
# The full-screen view currently open (deck, map or a card pile) and its kind.
var _overlay: Control = null
var _overlay_kind: String = ""


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_sync_from_manager()


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Invisible full-screen layer: clicking outside the options panel closes it.
	_blocker = Control.new()
	_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_blocker.visible = false
	_blocker.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_set_options_open(false))
	_root.add_child(_blocker)

	_gear_button = _make_corner_button(0, "Options", GearIcon.new())
	_gear_button.pressed.connect(func(): _set_options_open(not _panel.visible))

	_deck_button = _make_corner_button(1, "Deck", DeckIcon.new())
	_deck_button.pressed.connect(func(): _toggle_overlay("deck"))

	var map_button := _make_corner_button(2, "Map", MapIcon.new())
	map_button.pressed.connect(func(): _toggle_overlay("map"))

	_build_options_panel()


# index 0 = rightmost button, 1 = the one to its left, ...
func _make_corner_button(index: int, tooltip: String, icon: Control) -> Button:
	var btn := Button.new()
	btn.tooltip_text = tooltip
	btn.custom_minimum_size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	var right := -MARGIN - index * (BUTTON_SIZE + BUTTON_GAP)
	btn.offset_left = right - BUTTON_SIZE
	btn.offset_right = right
	btn.offset_top = MARGIN
	btn.offset_bottom = MARGIN + BUTTON_SIZE
	btn.focus_mode = Control.FOCUS_NONE
	_root.add_child(btn)
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(icon)
	return btn


func _build_options_panel() -> void:
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -PANEL_WIDTH - MARGIN
	_panel.offset_right = -MARGIN
	_panel.offset_top = MARGIN + BUTTON_SIZE + 6.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_root.add_child(_panel)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 6)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "Options"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", ACCENT)
	vbox.add_child(title)

	# ── Audio section ──
	vbox.add_child(_section_header("Audio"))

	var music_row := _make_row("Music")
	vbox.add_child(music_row[0])
	_music_slider = music_row[1]
	_music_value = music_row[2]
	_music_slider.value_changed.connect(func(v: float):
		AudioManager.set_music_volume(v / 100.0)
		_music_value.text = "%d%%" % int(v))

	var sfx_row := _make_row("Effects")
	vbox.add_child(sfx_row[0])
	_sfx_slider = sfx_row[1]
	_sfx_value = sfx_row[2]
	_sfx_slider.value_changed.connect(func(v: float):
		AudioManager.set_sfx_volume(v / 100.0)
		_sfx_value.text = "%d%%" % int(v))
	# Preview the new effects level when the user lets go of the slider.
	_sfx_slider.drag_ended.connect(func(_changed: bool): AudioManager.play_sfx("punch"))
	# New sections (gameplay, display...) can be added below with _section_header().


func _section_header(text: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var lbl := Label.new()
	lbl.text = text.to_upper()
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.6, 0.68, 0.82))
	box.add_child(lbl)
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 2)
	box.add_child(sep)
	return box


# Returns [row, slider, value_label].
func _make_row(caption: String) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)

	var lbl := Label.new()
	lbl.text = caption
	lbl.custom_minimum_size = Vector2(62, 0)
	lbl.add_theme_font_size_override("font_size", 14)
	row.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	_style_slider(slider)
	row.add_child(slider)

	var value := Label.new()
	value.custom_minimum_size = Vector2(44, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_font_size_override("font_size", 14)
	value.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	row.add_child(value)
	return [row, slider, value]


func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.05, 0.06, 0.09)
	track.set_border_width_all(1)
	track.border_color = Color(0.25, 0.3, 0.42)
	track.set_corner_radius_all(4)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var fill := StyleBoxFlat.new()
	fill.bg_color = ACCENT
	fill.set_corner_radius_all(4)
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	var fill_hl := fill.duplicate() as StyleBoxFlat
	fill_hl.bg_color = ACCENT.lightened(0.2)
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hl)
	slider.add_theme_icon_override("grabber", _circle_texture(14, Color(1, 0.95, 0.85)))
	slider.add_theme_icon_override("grabber_highlight", _circle_texture(16, Color.WHITE))


func _circle_texture(diameter: int, color: Color) -> ImageTexture:
	var img := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	var r := diameter / 2.0
	for y in range(diameter):
		for x in range(diameter):
			var d := Vector2(x + 0.5 - r, y + 0.5 - r).length()
			img.set_pixel(x, y, Color(color, clampf(r - d, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _sync_from_manager() -> void:
	_music_slider.set_value_no_signal(roundi(AudioManager.music_volume * 100.0))
	_sfx_slider.set_value_no_signal(roundi(AudioManager.sfx_volume * 100.0))
	_music_value.text = "%d%%" % int(_music_slider.value)
	_sfx_value.text = "%d%%" % int(_sfx_slider.value)


func _set_options_open(open: bool) -> void:
	if open:
		_close_overlay()
	_panel.visible = open
	_blocker.visible = open


# ── Full-screen views: deck, map, card piles ─────────────────────────────────

func _toggle_overlay(kind: String) -> void:
	if _overlay and _overlay_kind == kind:
		_close_overlay()
		return
	match kind:
		"deck":
			_open_overlay(kind, DeckViewer.new())
		"map":
			_open_overlay(kind, MapOverlay.new())


# Shows any list of cards (e.g. the draw or discard pile) in the deck viewer.
# Each entry is a scene path or {"path", "chips"} (see DeckViewer.card_paths).
func open_card_list(title: String, paths: Array, subtitle: String = "") -> void:
	var viewer := DeckViewer.new()
	viewer.title_text = title
	viewer.subtitle_text = subtitle
	viewer.card_paths = paths
	_open_overlay("list:" + title, viewer)


func _open_overlay(kind: String, view: Control) -> void:
	_close_overlay()
	_set_options_open(false)
	_overlay = view
	_overlay_kind = kind
	view.connect("closed", _close_overlay)
	_root.add_child(view)
	# Keep the corner buttons clickable above the view.
	_root.move_child(view, _blocker.get_index())


func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null
		_overlay_kind = ""


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		return
	if _panel.visible:
		_set_options_open(false)
		get_viewport().set_input_as_handled()
	elif _overlay:
		if not (_overlay is DeckViewer and (_overlay as DeckViewer).close_zoom()):
			_close_overlay()
		get_viewport().set_input_as_handled()


# View-only copy of the run map, shown over the current scene.
class MapOverlay extends Control:
	signal closed

	func _ready() -> void:
		position = Vector2.ZERO
		size = Vector2(1280, 720)
		mouse_filter = Control.MOUSE_FILTER_STOP
		var map = load("res://scripts/map/map_screen.gd").new()
		map.read_only = true
		add_child(map)
		var close_btn := Button.new()
		close_btn.text = "Close map"
		close_btn.custom_minimum_size = Vector2(150, 42)
		close_btn.position = Vector2((1280 - 150) / 2.0, 664)
		close_btn.add_theme_font_size_override("font_size", 18)
		close_btn.focus_mode = Control.FOCUS_NONE
		close_btn.pressed.connect(func(): closed.emit())
		add_child(close_btn)


# ── Icons drawn with primitives so they never depend on the font ─────────────

class GearIcon extends Control:
	func _draw() -> void:
		var c := size / 2.0
		var s := minf(size.x, size.y) / 40.0
		var col := Color(0.92, 0.94, 0.98)
		var teeth := 8
		var pts := PackedVector2Array()
		for i in range(teeth * 4):
			var a := TAU * i / (teeth * 4.0)
			var r := 13.0 if (i % 4) < 2 else 10.0
			pts.append(c + Vector2(cos(a), sin(a)) * r * s)
		draw_colored_polygon(pts, col)
		draw_circle(c, 4.5 * s, Color(0.12, 0.13, 0.18))


class DeckIcon extends Control:
	func _draw() -> void:
		var c := size / 2.0
		var s := minf(size.x, size.y) / 40.0
		var back := Color(0.55, 0.62, 0.78)
		var front := Color(0.92, 0.94, 0.98)
		var card_size := Vector2(15, 21) * s
		# Two cards fanned behind, one in front.
		for i: int in [0, 2, 1]:   # front card (1) drawn last
			var rot := (i - 1) * 0.28
			var offset := Vector2((i - 1) * 4.0, abs(i - 1) * 1.5) * s
			draw_set_transform(c + offset, rot, Vector2.ONE)
			var rect := Rect2(-card_size / 2.0, card_size)
			draw_rect(rect, front if i == 1 else back)
			draw_rect(rect, Color(0.12, 0.13, 0.18), false, 1.5 * s)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Little emblem on the front card.
		draw_circle(c + Vector2(0, 1) * s, 3.0 * s, Color(1.0, 0.72, 0.25))


# Folded map with a dotted route and an X.
class MapIcon extends Control:
	func _draw() -> void:
		var c := size / 2.0
		var s := minf(size.x, size.y) / 40.0
		var col := Color(0.92, 0.94, 0.98)
		var dim := Color(0.55, 0.62, 0.78)
		var xs := [-13.0, -4.5, 4.5, 13.0]
		var ys := [-9.0, -11.0, -9.0, -11.0]
		for i in range(3):
			var quad := PackedVector2Array([
				c + Vector2(xs[i], ys[i]) * s, c + Vector2(xs[i + 1], ys[i + 1]) * s,
				c + Vector2(xs[i + 1], ys[i + 1] + 20.0) * s, c + Vector2(xs[i], ys[i] + 20.0) * s])
			draw_colored_polygon(quad, col if i != 1 else dim)
		# Route and destination.
		var route := Color(0.12, 0.13, 0.18)
		for p in [Vector2(-9, 5), Vector2(-5, 1), Vector2(-1, 3), Vector2(3, -1)]:
			draw_circle(c + p * s, 1.1 * s, route)
		var x := c + Vector2(8, -4) * s
		draw_line(x + Vector2(-2.5, -2.5) * s, x + Vector2(2.5, 2.5) * s, Color(1.0, 0.35, 0.35), 1.8 * s)
		draw_line(x + Vector2(2.5, -2.5) * s, x + Vector2(-2.5, 2.5) * s, Color(1.0, 0.35, 0.35), 1.8 * s)
