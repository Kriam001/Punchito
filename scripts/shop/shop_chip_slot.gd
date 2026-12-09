@tool
extends Node2D
class_name ShopChipSlot

@export var cost: int = 8:
	set(v):
		cost = v
		if _cost_label: _cost_label.text = "%d screws" % cost

const SLOT_SIZE: float = 100.0

var _border: ColorRect
var _bg: ColorRect
var _placeholder_label: Label
var _cost_label: Label
var _hover_rect: ColorRect       # receives mouse events
var _tooltip: PanelContainer
var _tooltip_title: Label
var _tooltip_desc: RichTextLabel
var _tooltip_kw_boxes: HBoxContainer
var _chip: Chip = null
var _chip_script_path: String = ""
var is_sold: bool = false

signal purchased
signal slot_chip_bought(chip_path: String)
# Card chips: the shop asks for the card first and calls complete_purchase() once chosen.
signal card_chip_requested(slot: ShopChipSlot, chip_path: String)


func _ready() -> void:
	_build_visual()
	if not Engine.is_editor_hint():
		_build_tooltip()


func _build_visual() -> void:
	_border = ColorRect.new()
	_border.color = Color(0.45, 0.45, 0.5, 1.0)
	_border.size = Vector2(SLOT_SIZE, SLOT_SIZE)
	_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_border)

	_bg = ColorRect.new()
	_bg.color = Color(0.08, 0.08, 0.11, 1.0)
	_bg.position = Vector2(2.0, 2.0)
	_bg.size = Vector2(SLOT_SIZE - 4.0, SLOT_SIZE - 4.0)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	_placeholder_label = Label.new()
	_placeholder_label.text = "Chip"
	_placeholder_label.position = Vector2.ZERO
	_placeholder_label.size = Vector2(SLOT_SIZE, SLOT_SIZE)
	_placeholder_label.custom_minimum_size = Vector2(SLOT_SIZE, SLOT_SIZE)
	_placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_placeholder_label.add_theme_color_override("font_color", Color(0.35, 0.35, 0.4, 1.0))
	_placeholder_label.add_theme_font_size_override("font_size", 13)
	_placeholder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_placeholder_label)

	_cost_label = Label.new()
	_cost_label.text = "%d screws" % cost
	_cost_label.position = Vector2(0.0, SLOT_SIZE + 4.0)
	_cost_label.size = Vector2(SLOT_SIZE, 20.0)
	_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	_cost_label.add_theme_font_size_override("font_size", 11)
	_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cost_label)

	# Transparent rect covering the slot that captures mouse events.
	_hover_rect = ColorRect.new()
	_hover_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_hover_rect.position = Vector2.ZERO
	_hover_rect.size = Vector2(SLOT_SIZE, SLOT_SIZE)
	_hover_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_hover_rect)
	if not Engine.is_editor_hint():
		_hover_rect.mouse_entered.connect(_on_chip_hovered)
		_hover_rect.mouse_exited.connect(_on_chip_unhovered)
		_hover_rect.gui_input.connect(_on_hover_rect_gui_input)


func _build_tooltip() -> void:
	_tooltip = PanelContainer.new()
	_tooltip.visible = false
	_tooltip.z_as_relative = false
	_tooltip.z_index = 500
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_tooltip.add_theme_stylebox_override("panel", UIStyle.tooltip_style())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	_tooltip_title = Label.new()
	_tooltip_title.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
	_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_tooltip_title)

	_tooltip_desc = RichTextLabel.new()
	_tooltip_desc.bbcode_enabled = true
	_tooltip_desc.fit_content = true
	_tooltip_desc.scroll_active = false
	_tooltip_desc.meta_underlined = false
	_tooltip_desc.custom_minimum_size = Vector2(160.0, 0.0)
	_tooltip_desc.add_theme_font_size_override("normal_font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
	_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_tooltip_desc)

	_tooltip_kw_boxes = HBoxContainer.new()
	_tooltip_kw_boxes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_kw_boxes.add_theme_constant_override("separation", 4)
	vbox.add_child(_tooltip_kw_boxes)

	add_child(_tooltip)


func populate(chip: Chip, script_path: String = "") -> void:
	_placeholder_label.visible = false
	_chip = chip
	_chip_script_path = script_path
	_build_chip_visual(chip)


func _build_chip_visual(chip: Chip) -> void:
	var dark_color := Color(
		lerp(chip.color.r, 0.0, 0.55),
		lerp(chip.color.g, 0.0, 0.55),
		lerp(chip.color.b, 0.0, 0.55),
		1.0
	)

	_border.color = chip.color

	var panel_bg := ColorRect.new()
	panel_bg.color = dark_color
	panel_bg.position = Vector2(3.0, 3.0)
	panel_bg.size = Vector2(SLOT_SIZE - 6.0, SLOT_SIZE - 6.0)
	panel_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Insert before the hover rect so mouse events still reach it.
	add_child(panel_bg)
	move_child(panel_bg, get_child_count() - 2)

	# RichTextLabel + [center] tag guarantees horizontal centering at the paragraph
	# level, which is more reliable than Label.horizontal_alignment in a Node2D context.
	var name_rtl := RichTextLabel.new()
	name_rtl.bbcode_enabled = true
	name_rtl.fit_content = true
	name_rtl.scroll_active = false
	name_rtl.meta_underlined = false
	# Width must equal SLOT_SIZE so line-breaks happen at the right point.
	name_rtl.custom_minimum_size = Vector2(SLOT_SIZE, 0.0)
	name_rtl.size = Vector2(SLOT_SIZE, 0.0)
	name_rtl.text = "[center]" + chip.chip_name + "[/center]"
	name_rtl.add_theme_color_override("default_color", chip.color)
	name_rtl.add_theme_font_size_override("normal_font_size", 10)

	# Chip symbol in the upper part of the box; the name sits underneath.
	var icon := ChipIcon.make(chip, Vector2(58.0, 58.0))
	icon.position = Vector2((SLOT_SIZE - 58.0) / 2.0, 6.0)
	add_child(icon)
	move_child(icon, get_child_count() - 2)
	name_rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(name_rtl)
	move_child(name_rtl, get_child_count() - 2)
	# Defer vertical centering until after the layout pass sets fit_content height.
	call_deferred("_do_vertical_center", name_rtl)


func _do_vertical_center(lbl: RichTextLabel) -> void:
	if is_instance_valid(lbl):
		var h := float(lbl.get_content_height())
		# Name at the bottom of the box, under the chip symbol.
		lbl.position.y = max(0.0, SLOT_SIZE - h - 6.0)


func _on_chip_hovered() -> void:
	if _chip == null or _tooltip == null:
		return
	if not is_sold:
		_border.color = _chip.color.lightened(0.3)
	_tooltip_title.text = _chip.chip_name
	_tooltip.add_theme_stylebox_override("panel", UIStyle.tooltip_style(_chip.color))
	_tooltip_title.add_theme_color_override("font_color", _chip.color)
	var pal: Dictionary = CardStyle.rarity_palette(_chip.rarity)
	_tooltip_desc.text = "[color=#%s]%s[/color]
" % [(pal.accent as Color).to_html(false), CardStyle.rarity_name(_chip.rarity)] 		+ Keywords.apply_to_text(_chip.description)
	_build_keyword_boxes(_chip.description)
	_tooltip.reset_size()
	# Position tooltip above the chip slot.
	var tooltip_h: float = _tooltip.get_minimum_size().y
	_tooltip.position = Vector2(0.0, -tooltip_h - 6.0)
	_tooltip.visible = true


func _on_chip_unhovered() -> void:
	if _chip and not is_sold:
		_border.color = _chip.color
	if _tooltip:
		_tooltip.visible = false


func _on_hover_rect_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if is_sold or _chip == null:
		return
	if GameState.screws < cost:
		return
	if _chip is CardChip:
		if _tooltip:
			_tooltip.visible = false
		card_chip_requested.emit(self, _chip_script_path)
		return
	complete_purchase()


# Charges the chip and marks it sold. Slot chips then ask for a slot; player chips are equipped.
func complete_purchase() -> void:
	if is_sold:
		return
	is_sold = true
	AudioManager.play_sfx("card_place")
	GameState.screws -= cost
	_border.color = Color(0.3, 0.85, 0.3, 1.0)
	_cost_label.text = "Added!"
	_cost_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45, 1.0))
	if _tooltip:
		_tooltip.visible = false
	purchased.emit()
	if _chip is SlotChip:
		slot_chip_bought.emit(_chip_script_path)
	elif not (_chip is CardChip):
		GameState.add_chip(_chip_script_path)


func _build_keyword_boxes(text: String) -> void:
	for child in _tooltip_kw_boxes.get_children():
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

	const BOX_HEIGHT_ESTIMATE := 88.0
	const MAX_COLUMN_HEIGHT := 200.0
	var current_col := _new_keyword_column()
	_tooltip_kw_boxes.add_child(current_col)
	var col_height := 0.0

	for keyword in found:
		if col_height + BOX_HEIGHT_ESTIMATE > MAX_COLUMN_HEIGHT and col_height > 0.0:
			current_col = _new_keyword_column()
			_tooltip_kw_boxes.add_child(current_col)
			col_height = 0.0

		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var kw_color: Color = entry["color"]
		var kw_desc: String = entry["description"]

		var panel := PanelContainer.new()
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.custom_minimum_size = Vector2(136, 0)
		panel.add_theme_stylebox_override("panel", UIStyle.keyword_style(kw_color))
		current_col.add_child(panel)

		var margin := MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_theme_constant_override("margin_left", 9)
		margin.add_theme_constant_override("margin_top", 5)
		margin.add_theme_constant_override("margin_right", 7)
		margin.add_theme_constant_override("margin_bottom", 6)
		panel.add_child(margin)

		var inner := VBoxContainer.new()
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_theme_constant_override("separation", 2)
		margin.add_child(inner)

		var title_lbl := Label.new()
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.text = keyword
		title_lbl.add_theme_color_override("font_color", kw_color)
		title_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
		inner.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc_lbl.text = kw_desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size = Vector2(120, 0)
		desc_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
		inner.add_child(desc_lbl)

		col_height += BOX_HEIGHT_ESTIMATE


func _new_keyword_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	return col


func get_chip() -> Chip:
	return _chip


func get_slot_size() -> Vector2:
	return Vector2(SLOT_SIZE, SLOT_SIZE)
