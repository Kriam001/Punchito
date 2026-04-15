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
const PIP_COLOR_ON  := Color(1.0, 1.0, 1.0, 1.0)
const PIP_COLOR_OFF := Color(0.35, 0.35, 0.35, 1.0)
# GO button centre-x=1216, top y=384 — pips sit 24px above the button.
const PIP_AREA_CENTER_X := 1216.0
const PIP_AREA_Y := 358.0

var _pip_nodes: Array[ColorRect] = []

func _ready() -> void:
	deck.pile_counts_changed.connect(_on_pile_counts_changed)
	_on_pile_counts_changed(deck.cards_in_deck.size(), deck.cards_in_discard_pile.size())
	combat_manager.combat_ended.connect(_on_combat_ended)

	var chip_display: ChipDisplay = ChipDisplay.new()
	add_child(chip_display)
	chip_display.setup(player)

	var score_manager: ScoreManager = $ScoreManager
	score_manager.executions_changed.connect(_on_executions_changed)


func _rebuild_pips(total: int) -> void:
	for pip in _pip_nodes:
		pip.queue_free()
	_pip_nodes.clear()
	if total <= 0:
		return
	var row_w := total * PIP_SIZE + (total - 1) * PIP_GAP
	var start_x := PIP_AREA_CENTER_X - row_w / 2.0
	for i in range(total):
		var pip := ColorRect.new()
		pip.size = Vector2(PIP_SIZE, PIP_SIZE)
		pip.position = Vector2(start_x + i * (PIP_SIZE + PIP_GAP), PIP_AREA_Y)
		pip.color = PIP_COLOR_ON
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pip)
		_pip_nodes.append(pip)


func _on_executions_changed(remaining: int, total: int) -> void:
	if _pip_nodes.size() != total:
		_rebuild_pips(total)
	for i in range(_pip_nodes.size()):
		_pip_nodes[i].color = PIP_COLOR_ON if i < remaining else PIP_COLOR_OFF


func _on_combat_ended(result: String) -> void:
	if result == "victory":
		GameState.screws += randi_range(10, 30)
		var reward := RewardScreen.new()
		add_child(reward)
		reward.reward_done.connect(_on_reward_done)
	else:
		var game_over := GameOverScreen.new()
		add_child(game_over)


func _on_reward_done(chosen_path: String) -> void:
	if chosen_path != "":
		GameState.add_card(chosen_path)
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")


func _on_pile_counts_changed(draw_count: int, discard_count: int) -> void:
	draw_count_label.text = str(draw_count)
	discard_count_label.text = str(discard_count)


func _on_button_pressed() -> void:
	deck.draw_card()


func _on_shuffle_deck_button_pressed() -> void:
	deck.shuffle_deck()


func _on_reset_combat_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_add_slot_button_pressed() -> void:
	var random_type = randi_range(0, Types.CardSlotType.size() - 1)
	var slot = slot_manager.create_slot(random_type)
	command_zone.add_slot_to_command_zone(slot)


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
	else:
		GameState.add_chip(script_path)
		player.equip_chip((load(script_path) as GDScript).new())


func _on_debug_slot_chip_slot_selected(slot_idx: int, script_path: String) -> void:
	GameState.assign_chip_to_slot(slot_idx, script_path)
	var slots: Array[Slot] = $CommandZone.get_slots_in_command_zone()
	if slot_idx < slots.size():
		slots[slot_idx].plug_chip((load(script_path) as GDScript).new())
