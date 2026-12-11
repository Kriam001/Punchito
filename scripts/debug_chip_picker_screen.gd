extends CanvasLayer
class_name DebugChipPickerScreen

# All chip script paths available for debug selection.
const ALL_CHIP_SCRIPTS: Array[String] = [
	"res://scripts/chips/slot_chips/efficiency_chip.gd",
	"res://scripts/chips/slot_chips/defensive_chip.gd",
	"res://scripts/chips/slot_chips/recall_chip.gd",
	"res://scripts/chips/slot_chips/rainbow_chip.gd",
	"res://scripts/chips/slot_chips/offensive_chip.gd",
	"res://scripts/chips/slot_chips/purge_chip.gd",
	"res://scripts/chips/slot_chips/firewall_chip.gd",
	"res://scripts/chips/slot_chips/overload_chip.gd",
	"res://scripts/chips/player_chips/processing_unit_chip.gd",
	"res://scripts/chips/player_chips/parallel_processor_chip.gd",
	"res://scripts/chips/player_chips/combo_breaker_chip.gd",
	"res://scripts/chips/player_chips/repair_kit_chip.gd",
	"res://scripts/chips/card_chips/formatting_chip.gd",
	"res://scripts/chips/card_chips/ram_chip.gd",
	"res://scripts/chips/card_chips/booster_chip.gd",
]

signal chip_picked(script_path: String)

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const ROW_H := 64
const ROW_GAP := 8


func _ready() -> void:
	layer = 30
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.88)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var panel := PanelContainer.new()
	panel.position = Vector2(160, 40)
	panel.size = Vector2(VIEWPORT_W - 320, VIEWPORT_H - 80)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	# Header
	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = "Add chip (DEBUG)"
	title.add_theme_font_size_override("font_size", 18)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	var separator := HSeparator.new()
	vbox.add_child(separator)

	# Scrollable list
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", ROW_GAP)
	scroll.add_child(list)

	for script_path in ALL_CHIP_SCRIPTS:
		var chip: Chip = (load(script_path) as GDScript).new()
		var is_slot := chip is SlotChip
		var is_card := chip is CardChip

		# Container that drives the row height and holds the visible layout.
		var cell := Control.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size = Vector2(0, ROW_H)
		list.add_child(cell)

		# Background tint so the row looks like a button panel.
		var bg_rect := ColorRect.new()
		bg_rect.color = Color(0.18, 0.18, 0.22, 1.0)
		bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(bg_rect)

		# HBox fills the cell.
		var hbox := HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.add_theme_constant_override("separation", 12)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(hbox)

		# Chip symbol on the left edge.
		var swatch := ChipIcon.make(chip, Vector2(40.0 * maxf(1.0, ChipIcon.aspect_of(chip) * 0.75), 40.0))
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(swatch)

		# Name + description column, takes all available space.
		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(text_col)

		var name_lbl := Label.new()
		name_lbl.text = chip.chip_name
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", chip.color)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_col.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = chip.description
		desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 1.0))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text_col.add_child(desc_lbl)

		# Type badge on the right.
		var type_lbl := Label.new()
		type_lbl.text = "SLOT" if is_slot else ("CARD" if is_card else "PLAYER")
		type_lbl.add_theme_font_size_override("font_size", 12)
		type_lbl.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0, 1.0) if is_slot else (Color(0.6, 1.0, 0.6, 1.0) if is_card else Color(1.0, 0.8, 0.4, 1.0)))
		type_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		type_lbl.custom_minimum_size = Vector2(60, 0)
		type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		type_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(type_lbl)

		# Transparent overlay button — captures the click over the whole cell.
		var btn := Button.new()
		btn.flat = true
		btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var path_capture: String = script_path
		btn.pressed.connect(func(): _on_chip_chosen(path_capture))
		btn.mouse_entered.connect(func(): bg_rect.color = Color(0.28, 0.28, 0.34, 1.0))
		btn.mouse_exited.connect(func(): bg_rect.color = Color(0.18, 0.18, 0.22, 1.0))
		cell.add_child(btn)


func _on_chip_chosen(script_path: String) -> void:
	chip_picked.emit(script_path)
	queue_free()


func _close() -> void:
	chip_picked.emit("")
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()
