extends CanvasLayer
class_name SlotSelectionScreen

# Choose the slot for a slot chip (shop, rewards, debug).
# Shows the character's real slots at a reduced size: their type icon, their
# chip ports and the chip each one already has, so it is clear what you get and
# what would be replaced. Click a slot to pick it.

signal slot_selected(slot_idx: int)
# Only emitted when `cancellable` is on and the player backs out.
signal cancelled

var chip_path: String = ""
# Shows a Cancel button (used by the reward screen; the shop has already charged).
var cancellable := false

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const SLOT_SCENE := preload("res://scenes/slot.tscn")
const SLOT_SCALE := 0.8
const SLOT_SIZE := Vector2(208.0, 256.0)
const STRIP_H := 22.0          # chip port strip under the slot (slot.gd)
const SLOT_GAP := 70.0
const SLOTS_Y := 210.0


func _ready() -> void:
	layer = 30
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.92)
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var chip: Chip = null
	if not chip_path.is_empty():
		chip = (load(chip_path) as GDScript).new()

	var title := Label.new()
	title.text = "Choose a slot for " + (chip.chip_name if chip else "the chip")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", chip.color if chip else Color(0.95, 0.85, 0.5, 1.0))
	title.position = Vector2(0, 70)
	title.size = Vector2(VIEWPORT_W, 44)
	add_child(title)

	if chip:
		var desc := RichTextLabel.new()
		desc.bbcode_enabled = true
		desc.fit_content = true
		desc.scroll_active = false
		desc.text = "[center]" + Keywords.apply_to_text(chip.description) + "[/center]"
		desc.add_theme_font_size_override("normal_font_size", 17)
		desc.position = Vector2(240, 122)
		desc.size = Vector2(VIEWPORT_W - 480, 50)
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(desc)

	var layout: Array = GameState.get_slot_layout()
	var count: int = mini(layout.size(), GameState.slot_chip_assignments.size())
	var w := SLOT_SIZE.x * SLOT_SCALE
	var total_w := count * w + (count - 1) * SLOT_GAP
	var start_x := (VIEWPORT_W - total_w) / 2.0
	for i in range(count):
		_add_slot(i, layout[i], Vector2(start_x + i * (w + SLOT_GAP), SLOTS_Y))

	if cancellable:
		var cancel := Button.new()
		cancel.text = "Cancel"
		cancel.position = Vector2((VIEWPORT_W - 160) / 2.0, 610)
		cancel.size = Vector2(160, 50)
		cancel.add_theme_font_size_override("font_size", 18)
		cancel.pressed.connect(func():
			cancelled.emit()
			queue_free())
		add_child(cancel)


# One real slot (scaled down) with its chip, a caption and a click area.
func _add_slot(idx: int, type: int, pos: Vector2) -> void:
	var slot: Slot = SLOT_SCENE.instantiate()
	slot.slot_type = type
	slot.scale = Vector2(SLOT_SCALE, SLOT_SCALE)
	slot.position = pos
	add_child(slot)
	# Only a picture: it must not take cards or react like a combat slot.
	var area := slot.get_node("SlotRoot/SlotZoneArea") as Area2D
	area.remove_from_group("SlotZone")
	area.input_pickable = false
	area.monitorable = false
	var current_path: String = GameState.slot_chip_assignments[idx]
	var current: SlotChip = null
	if not current_path.is_empty():
		current = (load(current_path) as GDScript).new()
		slot.plug_chip(current)

	var h := (SLOT_SIZE.y + STRIP_H) * SLOT_SCALE
	var w := SLOT_SIZE.x * SLOT_SCALE

	var caption := Label.new()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 16)
	caption.position = pos + Vector2(-40, h + 12)
	caption.size = Vector2(w + 80, 48)
	if current:
		caption.text = "Slot %d\nReplaces %s" % [idx + 1, current.chip_name]
		caption.add_theme_color_override("font_color", Color(1.0, 0.7, 0.45))
	else:
		caption.text = "Slot %d\nFree port" % (idx + 1)
		caption.add_theme_color_override("font_color", Color(0.75, 0.95, 0.8))
	add_child(caption)

	# Transparent button over the slot: hover lights a frame around it.
	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = pos + Vector2(-10, -10)
	btn.size = Vector2(w + 20, h + 20 + 60)
	var empty := StyleBoxEmpty.new()
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1, 1, 1, 0.06)
	hover.border_color = Color(1.0, 0.85, 0.4, 0.95)
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(14)
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("focus", empty)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.z_index = 120   # Above the slot's port strip (z 92-93), so the whole slot is clickable.
	btn.pressed.connect(func(): _on_slot_pressed(idx))
	add_child(btn)


func _on_slot_pressed(slot_idx: int) -> void:
	slot_selected.emit(slot_idx)
	queue_free()
