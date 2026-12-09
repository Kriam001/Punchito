extends CanvasLayer
class_name SlotSelectionScreen

signal slot_selected(slot_idx: int)
# Only emitted when `cancellable` is on and the player backs out.
signal cancelled

var chip_path: String = ""
# Shows a Cancel button (used by the reward screen; the shop has already charged).
var cancellable := false

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const SLOT_COUNT := 3
const BTN_W := 200
const BTN_H := 90
const BTN_GAP := 30


func _ready() -> void:
	layer = 30
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.82)
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var chip_name := "Chip"
	if not chip_path.is_empty():
		chip_name = (load(chip_path) as GDScript).new().chip_name

	var title := Label.new()
	title.text = "Choose a slot for\n" + chip_name
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5, 1.0))
	title.position = Vector2(0, 170)
	title.size = Vector2(VIEWPORT_W, 90)
	add_child(title)

	var total_w := SLOT_COUNT * BTN_W + (SLOT_COUNT - 1) * BTN_GAP
	var start_x: int = (VIEWPORT_W - total_w) / 2

	for i in range(SLOT_COUNT):
		var btn_x := start_x + i * (BTN_W + BTN_GAP)

		var current_path: String = GameState.slot_chip_assignments[i]
		var current_label := "[Empty]"
		if not current_path.is_empty():
			current_label = (load(current_path) as GDScript).new().chip_name

		var btn := Button.new()
		btn.text = "Slot %d\n%s" % [i + 1, current_label]
		btn.position = Vector2(btn_x, 320)
		btn.size = Vector2(BTN_W, BTN_H)
		btn.add_theme_font_size_override("font_size", 16)
		var idx := i
		btn.pressed.connect(func(): _on_slot_pressed(idx))
		add_child(btn)

	if cancellable:
		var cancel := Button.new()
		cancel.text = "Cancel"
		cancel.position = Vector2((VIEWPORT_W - 160) / 2.0, 450)
		cancel.size = Vector2(160, 50)
		cancel.add_theme_font_size_override("font_size", 18)
		cancel.pressed.connect(func():
			cancelled.emit()
			queue_free())
		add_child(cancel)


func _on_slot_pressed(slot_idx: int) -> void:
	slot_selected.emit(slot_idx)
	queue_free()
