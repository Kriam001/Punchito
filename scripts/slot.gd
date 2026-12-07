extends Node2D
class_name Slot

const PulseConfig = preload("res://scripts/animations/PulseConfig.gd")

var command_card: Card = null
var slot_type: Types.CardSlotType = Types.CardSlotType.NOTHING
var upgrades: Array = [] # List of SlotUpgrade enum ints identifying current slot upgrades/buffs
var slot_tween: Tween = null
var burn_amount: int = 0
var disabled_turns: int = 0  # 0 = permanent, >0 = turns remaining
var was_used_this_turn: bool = false

# Chip port state
var equipped_chip: SlotChip = null
var port_count: int = 1

@onready var slot_root: Node2D = $SlotRoot
@onready var slot_type_label: Label = $SlotRoot/SlotTypeLabel
@onready var slot_background: ColorRect = $SlotRoot/SlotBackground
@onready var slot_background2: ColorRect = $SlotRoot/SlotBackground2
@onready var upgrades_container: VBoxContainer = $SlotRoot/UpgradesContainer
@onready var cross_overlay: Label = $SlotRoot/CrossOverlay

var is_crossed: bool = false

# Chip port UI nodes (built in _ready)
var _chip_ports_header: Panel = null
var _chip_ports_header_style: StyleBoxFlat = null
var _chip_ports_row: HBoxContainer = null
var _chip_tooltip: PanelContainer = null
var _chip_tooltip_title: Label = null
var _chip_tooltip_desc: RichTextLabel = null
var _chip_tooltip_keyword_boxes: HBoxContainer = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_slot_display()
	update_upgrades_display()
	_build_chip_ports_ui()
	_build_chip_tooltip_ui()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func update_slot_display() -> void:
	slot_type_label.text = Types.CardSlotType.keys()[slot_type]

	# Set colors according to slot type so cards and slots share a palette
	var main_color: Color
	match slot_type:
		Types.CardSlotType.ARM:
			main_color = Color(1.0, 0.6, 0.1, 1.0) # Orange
		Types.CardSlotType.LEG:
			main_color = Color(0.4, 0.95, 0.8, 1.0) # Light green/teal
		Types.CardSlotType.HEAD:
			main_color = Color(0.2, 0.4, 0.9, 1.0) # Darker blue
		Types.CardSlotType.ACCESORY:
			main_color = Color(1.0, 0.2, 0.2, 1.0) # Red
		Types.CardSlotType.NOTHING:
			main_color = Color(0.7, 0.7, 0.7, 1.0) # Gray
		_:
			main_color = Color(1, 1, 1, 1)

	# Dark variants matching the card dark theme.
	var dark_variant := Color(lerp(main_color.r, 0.0, 0.6), lerp(main_color.g, 0.0, 0.6), lerp(main_color.b, 0.0, 0.6), main_color.a)
	var light_variant := Color(lerp(main_color.r, 0.0, 0.35), lerp(main_color.g, 0.0, 0.35), lerp(main_color.b, 0.0, 0.35), main_color.a)

	# The ColorRects only define size/position now; a rounded "socket" panel is drawn instead.
	if slot_background:
		slot_background.color = Color(0, 0, 0, 0)
	if slot_background2:
		slot_background2.color = Color(0, 0, 0, 0)
	_update_slot_frame(main_color, dark_variant, light_variant)

	# Type name shown as a faint watermark (cards placed on top cover it).
	if slot_type_label:
		slot_type_label.modulate = Color(1, 1, 1, 1)
		slot_type_label.add_theme_color_override("font_color", Color(main_color, 0.45))
		slot_type_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
		slot_type_label.add_theme_constant_override("outline_size", 4)
		slot_type_label.add_theme_font_size_override("font_size", 26)

	# Update chip ports header color to match slot type if it exists
	if _chip_ports_header:
		var header_color := Color(
			lerp(main_color.r, 0.0, 0.75),
			lerp(main_color.g, 0.0, 0.75),
			lerp(main_color.b, 0.0, 0.75),
			1.0
		)
		_chip_ports_header_style.bg_color = header_color
		_chip_ports_header_style.border_color = Color(main_color, 0.45)


var _slot_frame_style: StyleBoxFlat = null
var _slot_inner_style: StyleBoxFlat = null


func _update_slot_frame(main_color: Color, dark_variant: Color, light_variant: Color) -> void:
	if _slot_frame_style == null:
		_slot_frame_style = StyleBoxFlat.new()
		_slot_frame_style.set_corner_radius_all(14)
		_slot_frame_style.set_border_width_all(3)
		_slot_frame_style.anti_aliasing = true
		_slot_frame_style.shadow_size = 8
		var frame := Panel.new()
		frame.name = "SlotFrame"
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.offset_left = slot_background.offset_left
		frame.offset_top = slot_background.offset_top
		frame.offset_right = slot_background.offset_right
		frame.offset_bottom = slot_background.offset_bottom
		frame.add_theme_stylebox_override("panel", _slot_frame_style)
		slot_root.add_child(frame)
		slot_root.move_child(frame, 0)

		# Inner recessed area where the card sits.
		_slot_inner_style = StyleBoxFlat.new()
		_slot_inner_style.set_corner_radius_all(10)
		_slot_inner_style.set_border_width_all(1)
		_slot_inner_style.anti_aliasing = true
		var inner := Panel.new()
		inner.name = "SlotInner"
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.offset_left = slot_background2.offset_left
		inner.offset_top = slot_background2.offset_top
		inner.offset_right = slot_background2.offset_right
		inner.offset_bottom = slot_background2.offset_bottom
		inner.add_theme_stylebox_override("panel", _slot_inner_style)
		slot_root.add_child(inner)
		slot_root.move_child(inner, 1)

	_slot_frame_style.bg_color = Color(dark_variant.darkened(0.3), 0.92)
	_slot_frame_style.border_color = light_variant.lerp(main_color, 0.5)
	_slot_frame_style.shadow_color = Color(main_color, 0.18)
	_slot_inner_style.bg_color = Color(0.02, 0.025, 0.04, 0.75)
	_slot_inner_style.border_color = Color(main_color, 0.25)


func update_upgrades_display() -> void:
	# Clear existing UI children
	for child in upgrades_container.get_children():
		child.queue_free()

	# Add a label per upgrade (simple textual badges)
	for upg in upgrades:
		# upg is an int from Types.SlotUpgrade
		var center := CenterContainer.new()
		var label := Label.new()
		var text := ""
		var color := Color(1, 1, 1)
		match upg:
			Types.SlotUpgrade.POWERED:
				text = "Empowered"
				color = Color(0.6, 1.0, 0.6)
			Types.SlotUpgrade.BURNED:
				text = "Burning x%d" % burn_amount
				color = Color(1.0, 0.6, 0.4)
			Types.SlotUpgrade.DISABLED:
				text = "Disabled %d" % disabled_turns if disabled_turns > 0 else "Disabled"
				color = Color(0.8, 0.4, 1.0)
			_:
				text = str(upg)
		label.text = text
		label.modulate = color
		center.add_child(label)
		upgrades_container.add_child(center)

	# Reflect disabled state on cross overlay
	if not is_crossed:
		cross_overlay.visible = has_upgrade(Types.SlotUpgrade.DISABLED)


func add_upgrade(upgrade: int) -> void:
	# Adds an upgrade (enum int) to this slot and updates the UI
	upgrades.append(upgrade)
	update_upgrades_display()
	if upgrade == Types.SlotUpgrade.POWERED:
		AudioManager.play_sfx("empower")
	# Play a small pulse to indicate the slot received an upgrade
	await play_pulse_animation()


func play_pulse_animation() -> void:
	if slot_tween and slot_tween.is_running():
		slot_tween.kill()
	slot_tween = PulseConfig.play(slot_root, PulseConfig.SLOT_SCALE)
	await slot_tween.finished


func remove_upgrade(upgrade: int) -> bool:
	# Removes the first matching upgrade (enum int). Returns true if removed.
	for i in range(upgrades.size()):
		if upgrades[i] == upgrade:
			upgrades.remove_at(i)
			update_upgrades_display()
			return true
	return false


func clear_upgrades() -> void:
	upgrades.clear()
	update_upgrades_display()


func has_upgrade(upgrade: int) -> bool:
	return upgrade in upgrades


func get_slot_size() -> Vector2:
	return slot_background.size


func get_slot_position() -> Vector2:
	return slot_root.global_position


func apply_burn(amount: int) -> void:
	burn_amount += amount
	AudioManager.play_sfx("burn")
	if not has_upgrade(Types.SlotUpgrade.BURNED):
		upgrades.append(Types.SlotUpgrade.BURNED)
	update_upgrades_display()
	await play_pulse_animation()


func play_burn_animation() -> void:
	AudioManager.play_sfx("burn")
	if slot_tween and slot_tween.is_running():
		slot_tween.kill()
	slot_tween = create_tween()
	var original_modulate := slot_root.modulate
	slot_tween.tween_property(slot_root, "modulate", Color(2.0, 0.7, 0.1, 1.0), 0.1)
	slot_tween.tween_property(slot_root, "modulate", original_modulate, 0.25)
	await slot_tween.finished


func is_disabled() -> bool:
	return has_upgrade(Types.SlotUpgrade.DISABLED)


func apply_disabled(turns: int = 0) -> void:
	disabled_turns = turns
	if not has_upgrade(Types.SlotUpgrade.DISABLED):
		upgrades.append(Types.SlotUpgrade.DISABLED)
	update_upgrades_display()
	await play_pulse_animation()


func tick_disabled() -> void:
	if not has_upgrade(Types.SlotUpgrade.DISABLED):
		return
	if disabled_turns == 0:  # permanent — never expires
		return
	disabled_turns -= 1
	if disabled_turns == 0:
		remove_upgrade(Types.SlotUpgrade.DISABLED)
	else:
		update_upgrades_display()


func set_crossed(crossed: bool) -> void:
	is_crossed = crossed
	# Keep overlay visible when slot is permanently disabled
	cross_overlay.visible = crossed or has_upgrade(Types.SlotUpgrade.DISABLED)


func get_command_card() -> Card:
	if command_card:
		return command_card
	else:
		return null


# ── Chip Port UI ──────────────────────────────────────────────────────────────

const _PORT_STRIP_H: float = 22.0   # height of the port strip above the slot
const _PORT_STRIP_GAP: float = 2.0  # gap between strip bottom and slot top

func _build_chip_ports_ui() -> void:
	# Compute slot-type-matched header color
	var main_color: Color
	match slot_type:
		Types.CardSlotType.ARM:      main_color = Color(1.0, 0.6, 0.1, 1.0)
		Types.CardSlotType.LEG:      main_color = Color(0.4, 0.95, 0.8, 1.0)
		Types.CardSlotType.HEAD:     main_color = Color(0.2, 0.4, 0.9, 1.0)
		Types.CardSlotType.ACCESORY: main_color = Color(1.0, 0.2, 0.2, 1.0)
		_:                           main_color = Color(0.7, 0.7, 0.7, 1.0)

	var header_color := Color(
		lerp(main_color.r, 0.0, 0.75),
		lerp(main_color.g, 0.0, 0.75),
		lerp(main_color.b, 0.0, 0.75),
		1.0
	)

	# Slot top edge in SlotRoot local space is y = -128.
	# Place the strip ABOVE that edge, so it never overlaps the card area.
	var strip_bottom: float = -128.0 - _PORT_STRIP_GAP
	var strip_top: float    = strip_bottom - _PORT_STRIP_H

	_chip_ports_header = Panel.new()
	_chip_ports_header.offset_left   = -70.0
	_chip_ports_header.offset_top    = strip_top
	_chip_ports_header.offset_right  =  70.0
	_chip_ports_header.offset_bottom = strip_bottom
	_chip_ports_header_style = StyleBoxFlat.new()
	_chip_ports_header_style.bg_color = header_color
	_chip_ports_header_style.set_border_width_all(1)
	_chip_ports_header_style.border_color = Color(main_color, 0.45)
	_chip_ports_header_style.corner_radius_top_left = 8
	_chip_ports_header_style.corner_radius_top_right = 8
	_chip_ports_header_style.anti_aliasing = true
	_chip_ports_header.add_theme_stylebox_override("panel", _chip_ports_header_style)
	_chip_ports_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_ports_header.z_index = 5
	slot_root.add_child(_chip_ports_header)

	# Row holding the port icons, centered inside the strip
	_chip_ports_row = HBoxContainer.new()
	_chip_ports_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_chip_ports_row.offset_left   = -104.0
	_chip_ports_row.offset_top    = strip_top
	_chip_ports_row.offset_right  =  104.0
	_chip_ports_row.offset_bottom = strip_bottom
	_chip_ports_row.add_theme_constant_override("separation", 4)
	_chip_ports_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_chip_ports_row.z_index = 6
	slot_root.add_child(_chip_ports_row)

	_rebuild_port_visuals()


func _rebuild_port_visuals() -> void:
	if not _chip_ports_row:
		return
	for child in _chip_ports_row.get_children():
		child.queue_free()
	for i in range(port_count):
		var chip_for_port: SlotChip = equipped_chip if i == 0 else null
		_chip_ports_row.add_child(_create_port_visual(chip_for_port))


func _create_port_visual(chip: SlotChip) -> PanelContainer:
	var port := PanelContainer.new()
	port.custom_minimum_size = Vector2(24.0, 14.0)

	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(4)
	style.anti_aliasing = true
	style.border_width_left   = 1
	style.border_width_right  = 1
	style.border_width_top    = 1
	style.border_width_bottom = 1

	if chip:
		style.bg_color = Color(chip.color.r * 0.25, chip.color.g * 0.25, chip.color.b * 0.25, 1.0)
		style.border_color = chip.color

		var center := CenterContainer.new()
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		port.add_child(center)

		var lbl := Label.new()
		lbl.text = chip.chip_name.left(2).to_upper()
		lbl.add_theme_font_size_override("font_size", 7)
		lbl.add_theme_color_override("font_color", chip.color)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		center.add_child(lbl)

		port.mouse_entered.connect(_on_chip_port_hovered)
		port.mouse_exited.connect(_on_chip_port_unhovered)
	else:
		style.bg_color    = Color(0.08, 0.08, 0.10, 1.0)
		style.border_color = Color(0.30, 0.30, 0.35, 1.0)

	port.add_theme_stylebox_override("panel", style)
	return port


func _build_chip_tooltip_ui() -> void:
	_chip_tooltip = PanelContainer.new()
	_chip_tooltip.visible = false
	_chip_tooltip.z_index = 500
	_chip_tooltip.z_as_relative = false
	_chip_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.12, 0.15, 0.96)
	style.border_width_left   = 1
	style.border_width_right  = 1
	style.border_width_top    = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.45, 0.45, 0.5, 1.0)
	style.corner_radius_top_left    = 3
	style.corner_radius_top_right   = 3
	style.corner_radius_bottom_left = 3
	style.corner_radius_bottom_right = 3
	_chip_tooltip.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   8)
	margin.add_theme_constant_override("margin_right",  8)
	margin.add_theme_constant_override("margin_top",    5)
	margin.add_theme_constant_override("margin_bottom", 5)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_tooltip.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	_chip_tooltip_title = Label.new()
	_chip_tooltip_title.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
	_chip_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_chip_tooltip_title)

	_chip_tooltip_desc = RichTextLabel.new()
	_chip_tooltip_desc.bbcode_enabled = true
	_chip_tooltip_desc.fit_content = true
	_chip_tooltip_desc.scroll_active = false
	_chip_tooltip_desc.meta_underlined = false
	_chip_tooltip_desc.custom_minimum_size = Vector2(140.0, 0.0)
	_chip_tooltip_desc.add_theme_font_size_override("normal_font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
	_chip_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_chip_tooltip_desc)

	_chip_tooltip_keyword_boxes = HBoxContainer.new()
	_chip_tooltip_keyword_boxes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_tooltip_keyword_boxes.add_theme_constant_override("separation", 4)
	vbox.add_child(_chip_tooltip_keyword_boxes)

	# Tooltip is a child of slot_root; positioned in its local coord space.
	# _on_chip_port_hovered will reposition it precisely when shown.
	_chip_tooltip.position = Vector2(-80.0, -200.0)
	slot_root.add_child(_chip_tooltip)


# ── Public chip management ─────────────────────────────────────────────────────

func pulse_chip_port() -> void:
	if not _chip_ports_row or _chip_ports_row.get_child_count() == 0:
		return
	var port: Control = _chip_ports_row.get_child(0)
	port.pivot_offset = port.size / 2.0
	await PulseConfig.play(port, PulseConfig.CHIP_SCALE).finished


func plug_chip(chip: SlotChip) -> void:
	equipped_chip = chip
	chip.on_slot_equipped(self)
	_rebuild_port_visuals()


func unplug_chip() -> void:
	if equipped_chip:
		equipped_chip.on_slot_removed(self)
		equipped_chip = null
	_rebuild_port_visuals()


# ── Tooltip hover callbacks ────────────────────────────────────────────────────

func _on_chip_port_hovered() -> void:
	if not equipped_chip or not _chip_tooltip:
		return
	_chip_tooltip_title.text = equipped_chip.chip_name
	_chip_tooltip_title.add_theme_color_override("font_color", equipped_chip.color)
	_chip_tooltip_desc.text = Keywords.apply_to_text(equipped_chip.description)
	_build_slot_keyword_boxes(equipped_chip.description)
	_chip_tooltip.reset_size()
	# Position above the port strip (strip top = -128 - gap - strip_h)
	var strip_top: float = -128.0 - _PORT_STRIP_GAP - _PORT_STRIP_H
	var half_w: float = max(_chip_tooltip.get_minimum_size().x, 160.0) * 0.5
	var tooltip_h: float = _chip_tooltip.get_minimum_size().y
	_chip_tooltip.position = Vector2(-half_w, strip_top - tooltip_h - 4.0)
	_chip_tooltip.visible = true


func _build_slot_keyword_boxes(text: String) -> void:
	for child in _chip_tooltip_keyword_boxes.get_children():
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
	_chip_tooltip_keyword_boxes.add_child(current_col)
	var col_height := 0.0

	for keyword in found:
		if col_height + BOX_HEIGHT_ESTIMATE > MAX_COLUMN_HEIGHT and col_height > 0.0:
			current_col = _new_keyword_column()
			_chip_tooltip_keyword_boxes.add_child(current_col)
			col_height = 0.0

		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var kw_color: Color = entry["color"]
		var kw_desc: String = entry["description"]

		var panel := PanelContainer.new()
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_theme_constant_override("margin_left", 5)
		margin.add_theme_constant_override("margin_top", 4)
		margin.add_theme_constant_override("margin_right", 5)
		margin.add_theme_constant_override("margin_bottom", 4)
		panel.add_child(margin)

		var inner_vbox := VBoxContainer.new()
		inner_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_vbox.add_theme_constant_override("separation", 2)
		margin.add_child(inner_vbox)

		var title_lbl := Label.new()
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.text = keyword
		title_lbl.add_theme_color_override("font_color", kw_color)
		title_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
		inner_vbox.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc_lbl.text = kw_desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size = Vector2(100, 0)
		desc_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
		inner_vbox.add_child(desc_lbl)

		col_height += BOX_HEIGHT_ESTIMATE


func _new_keyword_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	return col


func _on_chip_port_unhovered() -> void:
	if _chip_tooltip:
		_chip_tooltip.visible = false
