extends CanvasLayer
class_name RewardScreen

# After a won combat: a list of rewards the player collects one by one.
#   - Screws: added with a counting animation.
#   - Choose a card: opens the CardRewardPicker (3 cards, can go back).
#   - Chip (veteran and boss only): player chips are equipped straight away;
#     slot chips open the SlotSelectionScreen (with Cancel).
# What is offered depends on the fight (GameState.current_node_type).

# Emitted when the player presses Continue (rewards already applied to GameState).
signal reward_done

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const ROW_W := 520
const ROW_H := 74
const ROW_GAP := 16

# Screws, card rarity floor and chip per fight category.
const REWARDS := {
	"combat": {"screws": Vector2i(10, 20), "card_min": Card.Rarity.COMMON, "chip": false, "chip_min": Card.Rarity.COMMON},
	"veteran": {"screws": Vector2i(25, 40), "card_min": Card.Rarity.COMMON, "chip": true, "chip_min": Card.Rarity.COMMON},
	"boss": {"screws": Vector2i(60, 90), "card_min": Card.Rarity.RARE, "chip": true, "chip_min": Card.Rarity.RARE},
}

const SCREW_COLOR := Color(1.0, 0.85, 0.2)
const CARD_COLOR := Color(0.5, 0.8, 1.0)
const CHIP_COLOR := Color(0.75, 0.5, 1.0)
const DONE_COLOR := Color(0.3, 1.0, 0.45)

var _config: Dictionary
var _screws_amount := 0
var _chip_path := ""
var _screws_label: Label
var _rows: Dictionary = {}       # reward id -> Button
var _collected: Dictionary = {}  # reward id -> true
var _busy := false
var _confirm: Control


func _ready() -> void:
	layer = 20
	var category: String = GameState.current_node_type
	if not REWARDS.has(category):
		category = "combat"
	_config = REWARDS[category]
	var range_screws: Vector2i = _config.screws
	_screws_amount = randi_range(range_screws.x, range_screws.y)
	if _config.chip:
		_chip_path = _pick_chip(_config.chip_min)
	_build_ui(category)


# A random chip for the reward. Player chips the player already owns are left out.
func _pick_chip(min_rarity: int) -> String:
	var pool: Array = ShopManager.ALL_CHIP_SCRIPTS.filter(func(p):
		var c: Chip = (load(p) as GDScript).new()
		return c is SlotChip or c is CardChip or not GameState.owned_chips.has(p))
	var picks: Array = RarityTable.pick_chips(pool, 1, min_rarity)
	return picks[0] if not picks.is_empty() else ""


func _build_ui(category: String) -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.06, 0.85)
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	var title := _label({"veteran": "Veteran defeated!", "boss": "Boss defeated!"}.get(category, "Victory!"),
		UIConfig.REWARD_TITLE_FONT_SIZE, Color(1.0, 0.8, 0.4))
	title.position = Vector2(0, 70)
	title.size = Vector2(VIEWPORT_W, 55)
	add_child(title)

	_screws_label = _label("", 20, SCREW_COLOR)
	_screws_label.position = Vector2(0, 130)
	_screws_label.size = Vector2(VIEWPORT_W, 30)
	add_child(_screws_label)
	_update_screws_label(GameState.screws)

	var entries: Array = [
		["screws", "+%d Screws" % _screws_amount, SCREW_COLOR],
		["card", "Choose a card" + (" (Rare or better)" if _config.card_min >= Card.Rarity.RARE else ""), CARD_COLOR],
	]
	if not _chip_path.is_empty():
		var chip: Chip = (load(_chip_path) as GDScript).new()
		var kind := "slot chip" if chip is SlotChip else ("card chip" if chip is CardChip else "chip")
		entries.append(["chip", "%s %s: %s\n%s" % [CardStyle.rarity_name(chip.rarity), kind, chip.chip_name, chip.description], CHIP_COLOR])

	var y := 190.0
	for e in entries:
		var row := _reward_row(e[1], e[2])
		row.position = Vector2((VIEWPORT_W - ROW_W) / 2.0, y)
		var id: String = e[0]
		row.pressed.connect(func(): _on_row_pressed(id))
		add_child(row)
		_rows[id] = row
		y += row.size.y + ROW_GAP

	var cont := Button.new()
	cont.text = "Continue"
	cont.size = Vector2(200, 54)
	cont.position = Vector2((VIEWPORT_W - 200) / 2.0, maxf(y + 30.0, 560.0))
	cont.add_theme_font_size_override("font_size", UIConfig.REWARD_SKIP_BUTTON_FONT_SIZE)
	cont.pressed.connect(_on_continue_pressed)
	add_child(cont)


# A wide button with a wrapped label inside (Button text does not wrap to a fixed width).
func _reward_row(text: String, accent: Color) -> Button:
	var two_lines := text.contains("\n")
	var b := Button.new()
	b.size = Vector2(ROW_W, ROW_H + (26 if two_lines else 0))
	var label := Label.new()
	label.name = "Text"
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(22, 4)
	label.size = Vector2(ROW_W - 36, b.size.y - 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 16 if two_lines else 19)
	label.add_theme_color_override("font_color", accent)
	b.add_child(label)
	b.mouse_entered.connect(func():
		if not b.disabled:
			label.add_theme_color_override("font_color", Color.WHITE))
	b.mouse_exited.connect(func():
		if not b.disabled:
			label.add_theme_color_override("font_color", accent))
	var normal := UIStyle.keyword_style(accent)
	normal.content_margin_left = 22
	normal.content_margin_right = 14
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.09, 0.11, 0.18, 0.98)
	hover.shadow_size = 12
	var done := UIStyle.keyword_style(Color(DONE_COLOR, 0.5))
	done.content_margin_left = 22
	done.bg_color = Color(0.03, 0.05, 0.05, 0.9)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", done)
	return b


func _on_row_pressed(id: String) -> void:
	if _busy or _collected.has(id):
		return
	match id:
		"screws": _collect_screws()
		"card": _open_card_picker()
		"chip": _take_chip()


func _collect_screws() -> void:
	AudioManager.play_sfx("card_draw", 4.0)
	var before := GameState.screws
	GameState.screws += _screws_amount
	_mark_collected("screws", "Collected: +%d Screws" % _screws_amount)
	var tween := create_tween()
	tween.tween_method(func(v: float): _update_screws_label(roundi(v)), float(before), float(GameState.screws), 0.6)


func _open_card_picker() -> void:
	_busy = true
	var picker := CardRewardPicker.new()
	picker.min_rarity = _config.card_min
	add_child(picker)
	picker.card_picked.connect(func(path: String):
		_busy = false
		if path.is_empty():
			return
		GameState.add_card(path)
		var card: Card = load(path).instantiate()
		_mark_collected("card", "Added to deck: " + card.card_name)
		card.free())


func _take_chip() -> void:
	var chip: Chip = (load(_chip_path) as GDScript).new()
	if chip is SlotChip:
		_busy = true
		var screen := SlotSelectionScreen.new()
		screen.chip_path = _chip_path
		screen.cancellable = true
		add_child(screen)
		screen.slot_selected.connect(func(idx: int):
			_busy = false
			GameState.assign_chip_to_slot(idx, _chip_path)
			AudioManager.play_sfx("card_place")
			_mark_collected("chip", "Installed in slot %d: %s" % [idx + 1, chip.chip_name]))
		screen.cancelled.connect(func(): _busy = false)
	elif chip is CardChip:
		# Cancelling (or having no card that can take it) leaves the chip uncollected.
		_busy = true
		var picker := CardChipTargetScreen.new()
		picker.chip_path = _chip_path
		add_child(picker)
		picker.card_selected.connect(func(idx: int):
			_busy = false
			GameState.add_chip_to_card(idx, _chip_path)
			AudioManager.play_sfx("card_place")
			var card: Card = GameState.instantiate_deck_card(idx)
			_mark_collected("chip", "Plugged into %s: %s" % [card.card_name, chip.chip_name])
			card.free())
		picker.cancelled.connect(func(): _busy = false)
	else:
		GameState.add_chip(_chip_path)
		AudioManager.play_sfx("card_place")
		_mark_collected("chip", "Equipped: " + chip.chip_name)


func _mark_collected(id: String, text: String) -> void:
	_collected[id] = true
	var row: Button = _rows[id]
	row.disabled = true
	var label: Label = row.get_node("Text")
	label.text = text
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", DONE_COLOR)


func _on_continue_pressed() -> void:
	if _busy:
		return
	if _collected.size() < _rows.size():
		_show_confirm()
		return
	reward_done.emit()


func _show_confirm() -> void:
	if _confirm:
		return
	_busy = true
	_confirm = Control.new()
	_confirm.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	add_child(_confirm)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = _confirm.size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm.add_child(shade)
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", UIStyle.tooltip_style(Color(1.0, 0.72, 0.25)))
	panel.size = Vector2(460, 190)
	panel.position = (Vector2(VIEWPORT_W, VIEWPORT_H) - panel.size) / 2.0
	_confirm.add_child(panel)
	var msg := _label("Leave the remaining rewards behind?", 22, Color(1.0, 0.85, 0.55))
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.position = Vector2(20, 26)
	msg.size = Vector2(420, 70)
	panel.add_child(msg)
	var yes := Button.new()
	yes.text = "Leave"
	yes.size = Vector2(150, 48)
	yes.position = Vector2(60, 116)
	yes.add_theme_font_size_override("font_size", 18)
	yes.pressed.connect(func(): reward_done.emit())
	panel.add_child(yes)
	var no := Button.new()
	no.text = "Go back"
	no.size = Vector2(150, 48)
	no.position = Vector2(250, 116)
	no.add_theme_font_size_override("font_size", 18)
	no.pressed.connect(func():
		_confirm.queue_free()
		_confirm = null
		_busy = false)
	panel.add_child(no)


func _update_screws_label(value: int) -> void:
	_screws_label.text = "Screws: %d" % value


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 5)
	return l
