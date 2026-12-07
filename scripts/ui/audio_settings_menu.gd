extends CanvasLayer

# Small speaker button in the top-right corner, available in every scene.
# Clicking it opens a panel with Music / Effects volume sliders.
# Autoloaded as "AudioSettingsMenu"; volumes are stored by AudioManager.

const BUTTON_SIZE := 40.0
const MARGIN := 8.0
const PANEL_WIDTH := 270.0
const ACCENT := Color(1.0, 0.72, 0.25)

var _toggle: Button
var _icon: SpeakerIcon
var _blocker: Control
var _panel: PanelContainer
var _music_slider: HSlider
var _sfx_slider: HSlider
var _music_value: Label
var _sfx_value: Label


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_sync_from_manager()
	AudioManager.volumes_changed.connect(_update_icon)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Invisible full-screen layer: clicking outside the panel closes it.
	_blocker = Control.new()
	_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_blocker.visible = false
	_blocker.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_set_open(false))
	root.add_child(_blocker)

	_toggle = Button.new()
	_toggle.tooltip_text = "Audio"
	_toggle.custom_minimum_size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	_toggle.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toggle.offset_left = -BUTTON_SIZE - MARGIN
	_toggle.offset_right = -MARGIN
	_toggle.offset_top = MARGIN
	_toggle.offset_bottom = MARGIN + BUTTON_SIZE
	_toggle.focus_mode = Control.FOCUS_NONE
	_toggle.pressed.connect(func(): _set_open(not _panel.visible))
	root.add_child(_toggle)

	_icon = SpeakerIcon.new()
	_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle.add_child(_icon)

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -PANEL_WIDTH - MARGIN
	_panel.offset_right = -MARGIN
	_panel.offset_top = MARGIN + BUTTON_SIZE + 6.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(_panel)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 4)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "Audio"
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", ACCENT)
	vbox.add_child(title)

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
	var knob := _circle_texture(14, Color(1, 0.95, 0.85))
	slider.add_theme_icon_override("grabber", knob)
	slider.add_theme_icon_override("grabber_highlight", _circle_texture(16, Color.WHITE))


func _circle_texture(diameter: int, color: Color) -> ImageTexture:
	var img := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	var r := diameter / 2.0
	for y in range(diameter):
		for x in range(diameter):
			var d := Vector2(x + 0.5 - r, y + 0.5 - r).length()
			var a := clampf(r - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(color, a))
	return ImageTexture.create_from_image(img)


func _sync_from_manager() -> void:
	_music_slider.set_value_no_signal(roundi(AudioManager.music_volume * 100.0))
	_sfx_slider.set_value_no_signal(roundi(AudioManager.sfx_volume * 100.0))
	_music_value.text = "%d%%" % int(_music_slider.value)
	_sfx_value.text = "%d%%" % int(_sfx_slider.value)
	_update_icon()


func _update_icon() -> void:
	if _icon:
		_icon.muted = AudioManager.music_volume <= 0.001 and AudioManager.sfx_volume <= 0.001
		_icon.queue_redraw()


func _set_open(open: bool) -> void:
	_panel.visible = open
	_blocker.visible = open


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_set_open(false)
		get_viewport().set_input_as_handled()


# Speaker glyph drawn with primitives so it never depends on the font.
class SpeakerIcon extends Control:
	var muted: bool = false

	func _draw() -> void:
		var c := size / 2.0
		var col := Color(0.92, 0.94, 0.98)
		var s := minf(size.x, size.y) / 40.0
		var body := PackedVector2Array([
			c + Vector2(-11, -4) * s, c + Vector2(-5, -4) * s, c + Vector2(2, -10) * s,
			c + Vector2(2, 10) * s, c + Vector2(-5, 4) * s, c + Vector2(-11, 4) * s,
		])
		draw_colored_polygon(body, col)
		if muted:
			var red := Color(1.0, 0.35, 0.35)
			draw_line(c + Vector2(6, -5) * s, c + Vector2(14, 5) * s, red, 2.0 * s, true)
			draw_line(c + Vector2(14, -5) * s, c + Vector2(6, 5) * s, red, 2.0 * s, true)
		else:
			draw_arc(c + Vector2(3, 0) * s, 6.0 * s, -PI / 3.5, PI / 3.5, 12, col, 2.0 * s, true)
			draw_arc(c + Vector2(3, 0) * s, 11.0 * s, -PI / 3.2, PI / 3.2, 16, col, 2.0 * s, true)
