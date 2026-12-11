extends CanvasLayer
class_name CardChipTargetScreen

# Picks the deck card a card chip is plugged into (rewards, shop, debug).
# Every deck card is shown; the ones that can't take the chip (no free port,
# Scrap, or it already has the chip's keyword) are greyed out.
# If none can take it, the screen says so and only lets the player leave.
# The caller saves the choice (GameState.add_chip_to_card) on card_selected.

signal card_selected(deck_idx: int)
signal cancelled

var chip_path: String = ""

const SCREEN := Vector2(1280, 720)
const CARD_SCALE := 0.8
const CELL := Vector2(176, 240) * CARD_SCALE
const COLUMNS := 7
const GAP := 18
const GRID_POS := Vector2(40, 130)
const GRID_SIZE := Vector2(1200, 500)
const ACCENT := Color(1.0, 0.72, 0.25)
const GREY := Color(0.32, 0.32, 0.36, 1.0)


func _ready() -> void:
	layer = 30
	_build_ui()


func _build_ui() -> void:
	var chip: CardChip = (load(chip_path) as GDScript).new()

	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.02, 0.92)
	bg.size = SCREEN
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var title := Label.new()
	title.text = "Choose a card for " + chip.chip_name
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 24)
	title.size = Vector2(SCREEN.x, 44)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", chip.color.lightened(0.2))
	add_child(title)

	var desc := Label.new()
	desc.text = chip.description + "  ·  Greyed-out cards can't take it."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.position = Vector2(0, 74)
	desc.size = Vector2(SCREEN.x, 28)
	desc.add_theme_font_size_override("font_size", 17)
	desc.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	add_child(desc)

	var scroll := ScrollContainer.new()
	scroll.position = GRID_POS
	scroll.size = GRID_SIZE
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	# Margin so the hover pop-out and the plugged chips (left of the card) aren't clipped.
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 10 + int(CardTypeTab.HEIGHT * CARD_SCALE))   # Type capsule.
	margin.add_theme_constant_override("margin_bottom", 10)
	scroll.add_child(margin)

	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", GAP)
	grid.add_theme_constant_override("v_separation", GAP + int(CardTypeTab.HEIGHT * CARD_SCALE))
	margin.add_child(grid)

	var any_valid := false
	var count: int = GameState.get_deck_paths().size()
	for i in range(count):
		var card: Card = GameState.instantiate_deck_card(i)
		var valid := card.can_take_chip(chip)
		any_valid = any_valid or valid
		var cell := Control.new()
		cell.custom_minimum_size = CELL
		cell.pivot_offset = CELL / 2.0
		cell.mouse_filter = Control.MOUSE_FILTER_STOP if valid else Control.MOUSE_FILTER_IGNORE
		grid.add_child(cell)
		card.scale = Vector2(CARD_SCALE, CARD_SCALE)
		cell.add_child(card)
		_make_display_only(card)
		if not valid:
			cell.modulate = GREY
			continue
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var idx := i
		cell.mouse_entered.connect(func():
			card.highlight()
			cell.create_tween().tween_property(cell, "scale", Vector2(1.06, 1.06), 0.1))
		cell.mouse_exited.connect(func():
			card.unhighlight()
			cell.create_tween().tween_property(cell, "scale", Vector2.ONE, 0.1))
		cell.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_choose(idx))

	if not any_valid:
		var none := Label.new()
		none.text = "None of your cards can take this chip."
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.position = Vector2(0, 600)
		none.size = Vector2(SCREEN.x, 30)
		none.add_theme_font_size_override("font_size", 22)
		none.add_theme_color_override("font_color", Color(1.0, 0.5, 0.45))
		add_child(none)

	var leave := Button.new()
	leave.text = "Cancel" if any_valid else "Leave"
	leave.position = Vector2((SCREEN.x - 160) / 2.0, 650)
	leave.size = Vector2(160, 46)
	leave.add_theme_font_size_override("font_size", 18)
	leave.focus_mode = Control.FOCUS_NONE
	leave.pressed.connect(_cancel)
	add_child(leave)


# Cards here are only for looking at: no dragging and no tooltips.
func _make_display_only(card: Card) -> void:
	card.set_interaction_enabled(false)
	for c in card.find_children("*", "Control", true, false):
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _choose(deck_idx: int) -> void:
	card_selected.emit(deck_idx)
	queue_free()


func _cancel() -> void:
	cancelled.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_cancel()
