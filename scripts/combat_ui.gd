extends CanvasLayer

@onready var deck: Deck = $Deck
@onready var command_zone: CommandZone = $CommandZone
@onready var slot_manager: SlotManager = $SlotManager
@onready var draw_count_label: Label = $PileDisplays/DrawPile/DrawCountLabel
@onready var discard_count_label: Label = $PileDisplays/DiscardPile/DiscardCountLabel
@onready var combat_manager: Node = $CombatManager
@onready var player: Player = $Player

func _ready() -> void:
	deck.pile_counts_changed.connect(_on_pile_counts_changed)
	_on_pile_counts_changed(deck.cards_in_deck.size(), deck.cards_in_discard_pile.size())
	combat_manager.combat_ended.connect(_on_combat_ended)

	var chip_display: ChipDisplay = ChipDisplay.new()
	add_child(chip_display)
	chip_display.setup(player)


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
	#var slot = slot_manager.create_slot(Types.CardSlotType.ARM)
	command_zone.add_slot_to_command_zone(slot)
