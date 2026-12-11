extends CanvasLayer
class_name DebugCardPickerScreen

# Emitted with the chosen card scene path, or "" if closed without picking.
signal card_picked(scene_path: String)

const CARD_W := 130
const CARD_H := 180
const GAP_X := 20
const GAP_Y := 24
const COLS := 6
const VIEWPORT_W := 1280
const VIEWPORT_H := 720

var _scroll_at_press := 0


func _ready() -> void:
	layer = 30
	_build_ui()


func _build_ui() -> void:
	# Dark overlay — catches all clicks to prevent interaction with combat UI.
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.88)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	# Panel
	var panel := PanelContainer.new()
	panel.position = Vector2(40, 40)
	panel.size = Vector2(VIEWPORT_W - 80, VIEWPORT_H - 80)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	# Header row: title + close button
	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = "Add card to hand (DEBUG)"
	title.add_theme_font_size_override("font_size", 18)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	# Scrollable area for cards
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", GAP_X)
	grid.add_theme_constant_override("v_separation", GAP_Y)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	for scene_path in CardManager.ALL_CARD_SCENES + CardManager.SCRAP_CARD_SCENES:
		var card: Card = load(scene_path).instantiate()
		card.scene_path = scene_path

		var cell := Control.new()
		var tab_h := CardTypeTab.HEIGHT * 0.75   # Room above the card for its type capsule.
		cell.custom_minimum_size = Vector2(CARD_W, CARD_H + tab_h)
		grid.add_child(cell)

		# Scale the card to fit the cell.
		var card_native_size := Vector2(176, 240)
		var scale_factor := minf(float(CARD_W) / card_native_size.x, float(CARD_H) / card_native_size.y)
		card.scale = Vector2(scale_factor, scale_factor)
		card.position = Vector2(
			(CARD_W - card_native_size.x * scale_factor) / 2.0,
			(CARD_H - card_native_size.y * scale_factor) / 2.0 + tab_h
		)
		cell.add_child(card)
		# Disable interaction after the card has entered the tree (@onready nodes are now set).
		card.set_interaction_enabled(false)

		# Invisible button covers the cell and handles the click.
		var btn := Button.new()
		btn.flat = true
		btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		# PASS lets a finger drag that starts on a card reach the ScrollContainer (scroll on mobile).
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		var path_capture: String = scene_path
		# A finger drag that scrolled the list is not a pick.
		btn.button_down.connect(func(): _scroll_at_press = scroll.scroll_vertical)
		btn.pressed.connect(func():
			if absi(scroll.scroll_vertical - _scroll_at_press) <= 8:
				_on_card_chosen(path_capture))
		cell.add_child(btn)


func _on_card_chosen(scene_path: String) -> void:
	card_picked.emit(scene_path)
	queue_free()


func _close() -> void:
	card_picked.emit("")
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()
