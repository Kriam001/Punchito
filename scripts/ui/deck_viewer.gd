extends Control
class_name DeckViewer

# Full-screen view of a list of cards: the player's deck by default, or any other
# list (draw pile, discard pile) when `card_paths` and `title_text` are set before
# adding it to the tree.
#  - Scrollable grid of cards (sorted by body part, type and name).
#  - Hovering a card shows its full details in the side panel.
#  - Clicking a card shows it enlarged; click anywhere (or Esc) to go back.
# Opened from the OptionsMenu autoload (deck button, or OptionsMenu.open_card_list()).

signal closed

const CARD_SIZE := Vector2(176, 240)
const GRID_COLUMNS := 4
const GRID_GAP := 20
const GRID_POS := Vector2(36, 96)
const GRID_SIZE := Vector2(800, 600)
const DETAIL_POS := Vector2(866, 96)
const DETAIL_SIZE := Vector2(380, 600)
const ZOOM_SCALE := 1.85
const ACCENT := Color(1.0, 0.72, 0.25)
const SCREEN := Vector2(1280, 720)

var TYPE_ORDER := {
	Types.CardSlotType.ARM: 0, Types.CardSlotType.LEG: 1,
	Types.CardSlotType.HEAD: 2, Types.CardSlotType.ACCESORY: 3,
}

var title_text: String = "Your Deck"
var subtitle_text: String = ""
# null = the player's whole deck. Otherwise an Array whose entries are a scene path
# (String) or {"path": scene path, "chips": [card chip script paths]}, so the
# cards show their card chips in every viewer.
var card_paths: Variant = null

var _details: CardDetails
var _zoom_layer: Control = null
var _hovered_cell: Control = null


func _ready() -> void:
	position = Vector2.ZERO
	size = SCREEN
	mouse_filter = Control.MOUSE_FILTER_STOP

	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.03, 0.055, 1.0)
	bg.size = SCREEN
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var cards := _instantiate_deck()

	var title := Label.new()
	title.text = title_text
	title.position = Vector2(36, 18)
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", ACCENT)
	title.add_theme_constant_override("outline_size", 6)
	add_child(title)

	var count := Label.new()
	var extra := ("  ·  " + subtitle_text) if subtitle_text != "" else ""
	count.text = "%d card%s%s  ·  hover for details, click to enlarge" % [cards.size(), "" if cards.size() == 1 else "s", extra]
	count.position = Vector2(36 + title.get_minimum_size().x + 22, 34)
	count.add_theme_font_size_override("font_size", 16)
	count.add_theme_color_override("font_color", Color(0.68, 0.74, 0.86))
	add_child(count)

	_build_grid(cards)
	if cards.is_empty():
		var empty := Label.new()
		empty.text = "No cards here right now."
		empty.position = GRID_POS + Vector2(0, 220)
		empty.size = Vector2(GRID_SIZE.x, 40)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_theme_font_size_override("font_size", 22)
		empty.add_theme_color_override("font_color", Color(0.55, 0.6, 0.72))
		add_child(empty)

	_details = CardDetails.new()
	_details.position = DETAIL_POS
	_details.size = DETAIL_SIZE
	add_child(_details)
	_details.show_card(null)

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(120, 42)
	# Left of the corner buttons (deck / options) so they don't overlap.
	close_btn.position = Vector2(990, 30)
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(func(): closed.emit())
	add_child(close_btn)


func _instantiate_deck() -> Array[Card]:
	var cards: Array[Card] = []
	if card_paths == null:
		# The player's deck: each card with its card chips plugged in.
		for i in range(GameState.get_deck_paths().size()):
			cards.append(GameState.instantiate_deck_card(i))
	else:
		for entry in card_paths:
			var path: String = entry["path"] if entry is Dictionary else entry
			var chips: Array = entry.get("chips", []) if entry is Dictionary else []
			if not ResourceLoader.exists(path):
				continue
			cards.append(Card.make_with_chips(path, chips))
	cards.sort_custom(func(a: Card, b: Card) -> bool:
		var ta: int = TYPE_ORDER.get(a.card_type, 9)
		var tb: int = TYPE_ORDER.get(b.card_type, 9)
		if ta != tb:
			return ta < tb
		if a.card_subtype != b.card_subtype:
			return a.card_subtype < b.card_subtype
		return a.card_name < b.card_name)
	return cards


func _build_grid(cards: Array[Card]) -> void:
	var scroll := ScrollContainer.new()
	scroll.position = GRID_POS
	scroll.size = GRID_SIZE
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	# Margin so the hover pop-out of the first row/column isn't clipped.
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10 + int(CardTypeTab.HEIGHT))   # Room for the type capsule.
	margin.add_theme_constant_override("margin_bottom", 10)
	scroll.add_child(margin)

	var grid := GridContainer.new()
	grid.columns = GRID_COLUMNS
	grid.add_theme_constant_override("h_separation", GRID_GAP)
	grid.add_theme_constant_override("v_separation", GRID_GAP + int(CardTypeTab.HEIGHT))   # The capsule sticks out above each card.
	margin.add_child(grid)

	for card in cards:
		var cell := Control.new()
		cell.custom_minimum_size = CARD_SIZE
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cell.pivot_offset = CARD_SIZE / 2.0
		grid.add_child(cell)
		cell.add_child(card)
		_make_display_only(card)
		cell.mouse_entered.connect(_on_cell_hovered.bind(cell, card))
		cell.mouse_exited.connect(_on_cell_unhovered.bind(cell, card))
		cell.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_open_zoom(card))


# Cards here are only for looking at: no dragging, and their own small tooltips stay off
# (the side panel shows the same information, bigger).
func _make_display_only(card: Card) -> void:
	card.set_interaction_enabled(false)
	card.effect_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.card_slot_bonus_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in card.find_children("*", "Control", true, false):
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _on_cell_hovered(cell: Control, card: Card) -> void:
	_hovered_cell = cell
	card.highlight()
	var t := cell.create_tween()
	t.tween_property(cell, "scale", Vector2(1.05, 1.05), 0.1)
	_details.show_card(card)


func _on_cell_unhovered(cell: Control, card: Card) -> void:
	if _hovered_cell == cell:
		_hovered_cell = null
	card.unhighlight()
	var t := cell.create_tween()
	t.tween_property(cell, "scale", Vector2.ONE, 0.1)


# ── Enlarged view ─────────────────────────────────────────────────────────────

func _open_zoom(source: Card) -> void:
	close_zoom()
	AudioManager.play_sfx("card_draw")
	_zoom_layer = Control.new()
	_zoom_layer.size = SCREEN
	_zoom_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	# Only real clicks close the enlarged view; the mouse wheel must never close it
	# (it scrolls the card text instead, and never reaches the deck grid behind).
	_zoom_layer.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			close_zoom())
	add_child(_zoom_layer)

	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.02, 0.9)
	shade.size = SCREEN
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zoom_layer.add_child(shade)

	var big_size := CARD_SIZE * ZOOM_SCALE
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = Vector2(150, (720 - big_size.y) / 2.0)
	holder.size = big_size
	holder.pivot_offset = big_size / 2.0
	_zoom_layer.add_child(holder)

	var card: Card
	if source.deck_index >= 0:
		card = GameState.instantiate_deck_card(source.deck_index)
	else:
		card = Card.make_with_chips(source.scene_path, source.get_chip_paths())
	card.scale = Vector2(ZOOM_SCALE, ZOOM_SCALE)
	holder.add_child(card)
	_make_display_only(card)
	card.highlight()

	var details := CardDetails.new()
	details.big = true
	details.position = Vector2(150 + big_size.x + 50, (720 - 470) / 2.0)
	details.size = Vector2(520, 470)
	# PASS: clicks on the panel still close the view, the wheel scrolls its text.
	details.mouse_filter = Control.MOUSE_FILTER_PASS
	_zoom_layer.add_child(details)
	details.show_card(source)

	var hint := Label.new()
	hint.text = "Click anywhere to go back"
	hint.position = Vector2(0, 676)
	hint.size = Vector2(1280, 30)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.6, 0.66, 0.78))
	_zoom_layer.add_child(hint)

	# Pop-in animation.
	holder.scale = Vector2(0.6, 0.6)
	_zoom_layer.modulate.a = 0.0
	var t := _zoom_layer.create_tween().set_parallel(true)
	t.tween_property(_zoom_layer, "modulate:a", 1.0, 0.12)
	t.tween_property(holder, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Returns true if a zoomed card was open (and is now closed).
func close_zoom() -> bool:
	if _zoom_layer == null:
		return false
	_zoom_layer.queue_free()
	_zoom_layer = null
	return true


# ── Side panel with the full text of a card ──────────────────────────────────

class CardDetails extends PanelContainer:
	var big := false
	var _name: Label
	var _type: Label
	var _body: RichTextLabel

	func _ready() -> void:
		var margin := MarginContainer.new()
		for side in ["left", "right", "top", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 18)
		add_child(margin)
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		margin.add_child(vbox)
		_name = Label.new()
		_name.add_theme_font_size_override("font_size", 34 if big else 26)
		_name.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
		_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(_name)
		_type = Label.new()
		_type.add_theme_font_size_override("font_size", 18 if big else 15)
		vbox.add_child(_type)
		vbox.add_child(HSeparator.new())
		_body = RichTextLabel.new()
		_body.bbcode_enabled = true
		_body.fit_content = false
		_body.scroll_active = true
		_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		# In the enlarged view the text can be scrolled with the wheel.
		_body.mouse_filter = Control.MOUSE_FILTER_PASS if big else Control.MOUSE_FILTER_IGNORE
		_body.meta_underlined = false
		var fs := 20 if big else 16
		_body.add_theme_font_size_override("normal_font_size", fs)
		_body.add_theme_font_size_override("bold_font_size", fs)
		vbox.add_child(_body)

	func show_card(card: Card) -> void:
		if card == null:
			_name.text = "Card details"
			_type.text = ""
			_body.text = "[color=#8a94aa]Hover a card to read what it does.\nClick it to see it bigger.[/color]"
			return
		_name.text = card.card_name
		var type_col := _type_color(card.card_type)
		_type.text = _type_text(card)
		_type.add_theme_color_override("font_color", type_col)
		var t := "[b]Effect[/b]\n" + card.get_effect_bbcode()
		if not card.bonus_slot_effect.is_empty():
			t += "\n\n[b]Slot bonus[/b] [color=#8a94aa]([/color]%s[color=#8a94aa] slot)[/color]\n" % PartIcons.bbcode(card.card_type) \
				+ Keywords.apply_to_text(card.bonus_slot_effect)
		var kws := _keywords_in(card.get_effect_plain_text() + " " + card.bonus_slot_effect)
		if not kws.is_empty():
			t += "\n\n[b]Keywords[/b]"
			for kw in kws:
				var entry: Dictionary = Keywords.DEFINITIONS[kw]
				t += "\n[color=#%s]%s[/color]: [color=#c8d0e0]%s[/color]" % [
					(entry["color"] as Color).to_html(false), kw, entry["description"]]
		_body.text = t

	func _keywords_in(text: String) -> Array[String]:
		var found: Array[String] = []
		for keyword in Keywords.DEFINITIONS:
			var entry: Dictionary = Keywords.DEFINITIONS[keyword]
			var regex := RegEx.new()
			regex.compile("(?i)" + entry.get("pattern", keyword))
			if regex.search(text):
				found.append(keyword)
		return found

	func _type_name(t: int) -> String:
		match t:
			Types.CardSlotType.ARM: return "Arm"
			Types.CardSlotType.LEG: return "Leg"
			Types.CardSlotType.HEAD: return "Head"
			Types.CardSlotType.ACCESORY: return "Accessory"
		return "Any"

	func _type_text(card: Card) -> String:
		return "%s · %s · %s" % [_type_name(card.card_type), CardStyle.subtype_name(card.card_subtype),
			CardStyle.rarity_name(card.rarity)]

	func _type_color(t: int) -> Color:
		match t:
			Types.CardSlotType.ARM: return Color(1.0, 0.6, 0.1)
			Types.CardSlotType.LEG: return Color(0.4, 0.95, 0.8)
			Types.CardSlotType.HEAD: return Color(0.45, 0.6, 1.0)
			Types.CardSlotType.ACCESORY: return Color(1.0, 0.35, 0.35)
		return Color(0.85, 0.85, 0.85)
