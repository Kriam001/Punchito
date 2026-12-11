extends CanvasLayer

@onready var deck: Deck = $Deck
@onready var command_zone: CommandZone = $CommandZone
@onready var slot_manager: SlotManager = $SlotManager
@onready var draw_count_label: Label = $PileDisplays/DrawPile/DrawCountLabel
@onready var discard_count_label: Label = $PileDisplays/DiscardPile/DiscardCountLabel
@onready var combat_manager: Node = $CombatManager
@onready var player: Player = $Player

# Execution pips displayed above the GO button.
const PIP_SIZE := 14.0
const PIP_GAP := 6.0
const PIP_COLOR_ON  := Color(1.0, 0.72, 0.25, 1.0)
const PIP_COLOR_OFF := Color(0.12, 0.13, 0.17, 1.0)
# GO button centre-x=1216, top y=384 — pips sit 24px above the button.
const PIP_AREA_CENTER_X := 1216.0
const PIP_AREA_Y := 358.0

var _pip_nodes: Array[Panel] = []

func _ready() -> void:
	# The boss fight has its own track; it loops until the combat ends.
	AudioManager.play_music("boss" if GameState.is_boss_fight else "combat")
	deck.pile_counts_changed.connect(_on_pile_counts_changed)
	_on_pile_counts_changed(deck.cards_in_deck.size(), deck.cards_in_discard_pile.size())
	combat_manager.combat_ended.connect(_on_combat_ended)

	var chip_display: ChipDisplay = ChipDisplay.new()
	add_child(chip_display)
	chip_display.setup(player)

	var score_manager: ScoreManager = $ScoreManager
	score_manager.executions_changed.connect(_on_executions_changed)

	_make_pile_clickable($PileDisplays/DrawPile/DrawCardBorder, true)
	_make_pile_clickable($PileDisplays/DiscardPile/DiscardCardBorder, false)

	# Combat starts straight away (the map already picked the opponent).
	$StartCombatButton.hide()
	combat_manager.call_deferred("_on_start_combat_button_pressed")


# Clicking a pile opens a list of the cards in it (draw pile sorted, so the
# order of the next draws is not revealed).
func _make_pile_clickable(pile: Control, is_draw: bool) -> void:
	pile.mouse_filter = Control.MOUSE_FILTER_STOP
	pile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pile.tooltip_text = "Click to see the draw pile" if is_draw else "Click to see the discard pile"
	pile.mouse_entered.connect(func() -> void: pile.modulate = Color(1.25, 1.25, 1.4))
	pile.mouse_exited.connect(func() -> void: pile.modulate = Color.WHITE)
	pile.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			pile.accept_event()
			_open_pile(is_draw))


func _open_pile(is_draw: bool) -> void:
	var cards: Array = deck.cards_in_deck if is_draw else deck.cards_in_discard_pile
	# Each card with its card chips: they are part of the card.
	var paths: Array = []
	for c in cards:
		if c != null and is_instance_valid(c) and c.scene_path != "":
			paths.append({"path": c.scene_path, "chips": c.get_chip_paths()})
	if is_draw:
		OptionsMenu.open_card_list("Draw Pile", paths, "shown sorted, not in draw order")
	else:
		OptionsMenu.open_card_list("Discard Pile", paths)


func _rebuild_pips(total: int) -> void:
	for pip in _pip_nodes:
		pip.queue_free()
	_pip_nodes.clear()
	if total <= 0:
		return
	var row_w := total * PIP_SIZE + (total - 1) * PIP_GAP
	var start_x := PIP_AREA_CENTER_X - row_w / 2.0
	for i in range(total):
		var pip := Panel.new()
		pip.size = Vector2(PIP_SIZE, PIP_SIZE)
		pip.position = Vector2(start_x + i * (PIP_SIZE + PIP_GAP), PIP_AREA_Y)
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(int(PIP_SIZE / 2.0))
		style.set_border_width_all(2)
		style.anti_aliasing = true
		pip.add_theme_stylebox_override("panel", style)
		_set_pip_color(pip, PIP_COLOR_ON)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pip)
		_pip_nodes.append(pip)


func _on_executions_changed(remaining: int, total: int) -> void:
	if _pip_nodes.size() != total:
		_rebuild_pips(total)
	for i in range(_pip_nodes.size()):
		_set_pip_color(_pip_nodes[i], PIP_COLOR_ON if i < remaining else PIP_COLOR_OFF)


func _set_pip_color(pip: Panel, color: Color) -> void:
	var style := pip.get_theme_stylebox("panel") as StyleBoxFlat
	if style == null:
		return
	var lit := color == PIP_COLOR_ON
	style.bg_color = color
	style.border_color = color.lightened(0.4) if lit else Color(0.2, 0.22, 0.28)
	style.shadow_color = Color(color, 0.6) if lit else Color(0, 0, 0, 0)
	style.shadow_size = 6 if lit else 0


func _on_combat_ended(result: String) -> void:
	if result == "victory":
		AudioManager.play_music("menu")
		# Screws, card and chip rewards are collected on the RewardScreen.
		var reward := RewardScreen.new()
		add_child(reward)
		reward.reward_done.connect(_on_reward_done)
	else:
		AudioManager.stop_music()
		AudioManager.play_sfx("defeat")
		var game_over := GameOverScreen.new()
		add_child(game_over)


func _on_reward_done() -> void:
	if GameState.is_boss_fight:
		add_child(RunCompleteScreen.new())
	else:
		get_tree().change_scene_to_file("res://scenes/map.tscn")


func _on_pile_counts_changed(draw_count: int, discard_count: int) -> void:
	draw_count_label.text = str(draw_count)
	discard_count_label.text = str(discard_count)


func _on_button_pressed() -> void:
	deck.draw_card()


func _on_shuffle_deck_button_pressed() -> void:
	deck.shuffle_deck()


func _on_reset_combat_button_pressed() -> void:
	get_tree().reload_current_scene()


# Debug panels (DebugCombatPanel): edit slots, statuses, slot statuses.
func _on_add_slot_button_pressed() -> void:
	_open_debug_panel(DebugCombatPanel.Mode.SLOTS)


func _on_debug_status_button_pressed() -> void:
	_open_debug_panel(DebugCombatPanel.Mode.STATUS)


func _on_debug_slot_status_button_pressed() -> void:
	_open_debug_panel(DebugCombatPanel.Mode.SLOT_STATUS)


func _open_debug_panel(m: int) -> void:
	var panel := DebugCombatPanel.new()
	panel.mode = m
	panel.combat_ui = self
	add_child(panel)


func _on_debug_add_card_button_pressed() -> void:
	var picker = load("res://scripts/debug_card_picker_screen.gd").new()
	add_child(picker)
	picker.card_picked.connect(_on_debug_card_picked)


func _on_debug_card_picked(scene_path: String) -> void:
	if scene_path.is_empty():
		return
	var card: Card = load(scene_path).instantiate()
	card.scene_path = scene_path
	# Add to the deck's discard pile so it becomes part of the deck permanently,
	# then put it directly in hand via the hand zone.
	deck.cards_in_discard_pile.append(card)
	await deck.hand_zone.add_card_to_hand_animated(card, Vector2(640, 400))


func _on_debug_add_chip_button_pressed() -> void:
	var picker = load("res://scripts/debug_chip_picker_screen.gd").new()
	add_child(picker)
	picker.chip_picked.connect(_on_debug_chip_picked)


func _on_debug_chip_picked(script_path: String) -> void:
	if script_path.is_empty():
		return
	var chip: Chip = (load(script_path) as GDScript).new()
	if chip is SlotChip:
		var screen := SlotSelectionScreen.new()
		screen.chip_path = script_path
		add_child(screen)
		screen.slot_selected.connect(func(idx: int): _on_debug_slot_chip_slot_selected(idx, script_path))
	elif chip is CardChip:
		var picker := CardChipTargetScreen.new()
		picker.chip_path = script_path
		add_child(picker)
		picker.card_selected.connect(func(idx: int): _on_debug_card_chip_card_selected(idx, script_path))
	else:
		GameState.add_chip(script_path)
		player.equip_chip((load(script_path) as GDScript).new())


# Saves the chip for the deck and plugs it into that card's copy in this combat too.
func _on_debug_card_chip_card_selected(deck_idx: int, script_path: String) -> void:
	GameState.add_chip_to_card(deck_idx, script_path)
	var live: Array = deck.cards_in_deck + deck.cards_in_discard_pile + deck.hand_zone.get_cards_in_hand()
	for card in live:
		if card is Card and card.deck_index == deck_idx:
			card.attach_chip((load(script_path) as GDScript).new())
			break


func _on_debug_slot_chip_slot_selected(slot_idx: int, script_path: String) -> void:
	GameState.assign_chip_to_slot(slot_idx, script_path)
	var slots: Array[Slot] = $CommandZone.get_slots_in_command_zone()
	if slot_idx < slots.size():
		slots[slot_idx].plug_chip((load(script_path) as GDScript).new())
