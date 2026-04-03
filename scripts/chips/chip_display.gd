extends Control
class_name ChipDisplay

const CHIP_SIZE := 48
const VIEWPORT_W := 1280.0

var _player: Player
var _center_wrapper: CenterContainer
var _chips_row: HBoxContainer
var _tooltip: PanelContainer
var _tooltip_title: Label
var _tooltip_desc: RichTextLabel
var _tooltip_keyword_boxes: HBoxContainer


func _ready() -> void:
	# Cover the full viewport so the tooltip can appear anywhere,
	# but pass all mouse events through to the game.
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# CenterContainer anchored to the top horizontally centers the chips row.
	_center_wrapper = CenterContainer.new()
	_center_wrapper.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_center_wrapper.offset_bottom = CHIP_SIZE + 16
	_center_wrapper.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_center_wrapper)

	_chips_row = HBoxContainer.new()
	_chips_row.add_theme_constant_override("separation", 6)
	_chips_row.mouse_filter = MOUSE_FILTER_IGNORE
	_center_wrapper.add_child(_chips_row)

	_build_tooltip()


func setup(player: Player) -> void:
	_player = player
	_player.chips_changed.connect(_rebuild)
	_rebuild()


func _build_tooltip() -> void:
	_tooltip = PanelContainer.new()
	_tooltip.visible = false
	_tooltip.mouse_filter = MOUSE_FILTER_IGNORE
	_tooltip.z_index = 100

	var stylebox := StyleBoxFlat.new()
	stylebox.bg_color = Color(0.22, 0.22, 0.25, 1.0)
	stylebox.border_width_left = 1
	stylebox.border_width_right = 1
	stylebox.border_width_top = 1
	stylebox.border_width_bottom = 1
	stylebox.border_color = Color(0.45, 0.45, 0.5, 1.0)
	_tooltip.add_theme_stylebox_override("panel", stylebox)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	margin.mouse_filter = MOUSE_FILTER_IGNORE
	_tooltip.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	margin.add_child(vbox)

	_tooltip_title = Label.new()
	_tooltip_title.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
	_tooltip_title.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_child(_tooltip_title)

	_tooltip_desc = RichTextLabel.new()
	_tooltip_desc.bbcode_enabled = true
	_tooltip_desc.fit_content = true
	_tooltip_desc.scroll_active = false
	_tooltip_desc.meta_underlined = false
	_tooltip_desc.custom_minimum_size = Vector2(140, 0)
	_tooltip_desc.add_theme_font_size_override("normal_font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
	_tooltip_desc.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_child(_tooltip_desc)

	_tooltip_keyword_boxes = HBoxContainer.new()
	_tooltip_keyword_boxes.mouse_filter = MOUSE_FILTER_IGNORE
	_tooltip_keyword_boxes.add_theme_constant_override("separation", 4)
	vbox.add_child(_tooltip_keyword_boxes)

	add_child(_tooltip)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in _chips_row.get_children():
		child.queue_free()

	if _player == null:
		return

	for chip in _player.active_chips:
		_add_chip_box(chip)


func _add_chip_box(chip: Chip) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(CHIP_SIZE, CHIP_SIZE)

	var dark_color := Color(
		lerp(chip.color.r, 0.0, 0.55),
		lerp(chip.color.g, 0.0, 0.55),
		lerp(chip.color.b, 0.0, 0.55),
		1.0
	)
	var stylebox := StyleBoxFlat.new()
	stylebox.bg_color = dark_color
	stylebox.border_width_left = 2
	stylebox.border_width_right = 2
	stylebox.border_width_top = 2
	stylebox.border_width_bottom = 2
	stylebox.border_color = chip.color
	stylebox.corner_radius_top_left = 4
	stylebox.corner_radius_top_right = 4
	stylebox.corner_radius_bottom_left = 4
	stylebox.corner_radius_bottom_right = 4
	panel.add_theme_stylebox_override("panel", stylebox)

	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_child(center)

	var icon_label := Label.new()
	icon_label.text = chip.chip_name.left(2).to_upper()
	icon_label.add_theme_font_size_override("font_size", UIConfig.CHIP_ICON_FONT_SIZE)
	icon_label.add_theme_color_override("font_color", chip.color)
	icon_label.mouse_filter = MOUSE_FILTER_IGNORE
	center.add_child(icon_label)

	panel.mouse_entered.connect(_on_chip_hovered.bind(chip, panel))
	panel.mouse_exited.connect(_on_chip_unhovered)

	_chips_row.add_child(panel)


func _on_chip_hovered(chip: Chip, chip_panel: Control) -> void:
	_tooltip_title.text = chip.chip_name
	_tooltip_title.add_theme_color_override("font_color", chip.color)
	_tooltip_desc.text = Keywords.apply_to_text(chip.description)
	_build_keyword_boxes(chip.description)

	# Position tooltip below the chip.
	# Clamp horizontally so it doesn't go off the right edge.
	_tooltip.reset_size()
	var chip_pos: Vector2 = chip_panel.global_position
	var tooltip_x: float = clamp(chip_pos.x, 0.0, VIEWPORT_W - _tooltip.get_minimum_size().x - 8.0)
	var tooltip_y: float = chip_pos.y + chip_panel.size.y + 4.0
	_tooltip.position = Vector2(tooltip_x, tooltip_y)
	_tooltip.visible = true


func _on_chip_unhovered() -> void:
	_tooltip.visible = false


func _build_keyword_boxes(text: String) -> void:
	for child in _tooltip_keyword_boxes.get_children():
		child.free()

	var found: Array[String] = []
	for keyword in Keywords.DEFINITIONS:
		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var pattern: String = entry.get("pattern", keyword)
		var regex := RegEx.new()
		regex.compile("(?i)" + pattern)
		if regex.search(text):
			found.append(keyword)

	if found.is_empty():
		return

	const BOX_HEIGHT_ESTIMATE := 75.0
	const MAX_COLUMN_HEIGHT := 200.0

	var current_col := _new_keyword_column()
	_tooltip_keyword_boxes.add_child(current_col)
	var col_height := 0.0

	for keyword in found:
		if col_height + BOX_HEIGHT_ESTIMATE > MAX_COLUMN_HEIGHT and col_height > 0.0:
			current_col = _new_keyword_column()
			_tooltip_keyword_boxes.add_child(current_col)
			col_height = 0.0

		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var kw_color: Color = entry["color"]
		var kw_desc: String = entry["description"]

		var panel := PanelContainer.new()
		panel.mouse_filter = MOUSE_FILTER_IGNORE
		panel.custom_minimum_size = Vector2(110, 0)
		var stylebox := StyleBoxFlat.new()
		stylebox.bg_color = Color(0.18, 0.18, 0.21, 1.0)
		stylebox.border_width_left = 1
		stylebox.border_width_right = 1
		stylebox.border_width_top = 1
		stylebox.border_width_bottom = 1
		stylebox.border_color = Color(0.4, 0.4, 0.4, 1.0)
		panel.add_theme_stylebox_override("panel", stylebox)
		current_col.add_child(panel)

		var margin := MarginContainer.new()
		margin.mouse_filter = MOUSE_FILTER_IGNORE
		margin.add_theme_constant_override("margin_left", 5)
		margin.add_theme_constant_override("margin_top", 4)
		margin.add_theme_constant_override("margin_right", 5)
		margin.add_theme_constant_override("margin_bottom", 4)
		panel.add_child(margin)

		var inner_vbox := VBoxContainer.new()
		inner_vbox.mouse_filter = MOUSE_FILTER_IGNORE
		inner_vbox.add_theme_constant_override("separation", 2)
		margin.add_child(inner_vbox)

		var title_lbl := Label.new()
		title_lbl.mouse_filter = MOUSE_FILTER_IGNORE
		title_lbl.text = keyword
		title_lbl.add_theme_color_override("font_color", kw_color)
		title_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
		inner_vbox.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.mouse_filter = MOUSE_FILTER_IGNORE
		desc_lbl.text = kw_desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size = Vector2(100, 0)
		desc_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
		inner_vbox.add_child(desc_lbl)

		col_height += BOX_HEIGHT_ESTIMATE


func _new_keyword_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.mouse_filter = MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	return col
