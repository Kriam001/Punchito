extends Node
class_name ShopManager

# All chip script paths available in the shop pool.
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


# Assign these in the editor to the ShopCardSlot nodes in the scene.
@export var card_slots: Array[NodePath] = []
# Assign these in the editor to the ShopChipSlot nodes in the scene.
@export var chip_slots: Array[NodePath] = []
# Assign to the ScrewsLabel node so the shop displays current currency.
@export var screws_label_path: NodePath = NodePath("")
# Assign to the LeaveButton node so the player can exit the shop.
@export var leave_button_path: NodePath = NodePath("")


func _ready() -> void:
	AudioManager.play_music("menu")
	# Defer so all sibling nodes have run their _ready first.
	call_deferred("_populate_cards")
	call_deferred("_populate_chips")
	call_deferred("_setup_ui")


func _setup_ui() -> void:
	_update_screws_label()
	if not leave_button_path.is_empty():
		var btn := get_node_or_null(leave_button_path) as Button
		if btn:
			btn.pressed.connect(_on_leave_pressed)


func _on_leave_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/map.tscn")


func _populate_cards() -> void:
	var pool: Array = GameState.get_card_pool()
	# Rarer cards show up less often (RarityTable.WEIGHTS) and cost more.
	var slot_paths: Array = card_slots.filter(func(np): return not np.is_empty())
	var available: Array = RarityTable.pick_cards(pool, slot_paths.size())
	for i in range(slot_paths.size()):
		var slot: ShopCardSlot = get_node(slot_paths[i])
		if i < available.size():
			var card: Card = load(available[i]).instantiate()
			card.scene_path = available[i]
			slot.cost = RarityTable.card_price(card.rarity)
			slot.populate(card)
			slot.purchased.connect(_on_item_purchased)


func _populate_chips() -> void:
	var slot_paths: Array = chip_slots.filter(func(np): return not np.is_empty())
	var available: Array = RarityTable.pick_chips(ALL_CHIP_SCRIPTS, slot_paths.size())
	for i in range(slot_paths.size()):
		var slot: ShopChipSlot = get_node(slot_paths[i])
		if i < available.size():
			var path: String = available[i]
			var chip: Chip = load(path).new()
			slot.cost = RarityTable.chip_price(chip.rarity)
			slot.populate(chip, path)
			slot.purchased.connect(_on_item_purchased)
			slot.slot_chip_bought.connect(_on_slot_chip_bought)
			slot.card_chip_requested.connect(_on_card_chip_requested)


func _on_item_purchased() -> void:
	_update_screws_label()


func _on_slot_chip_bought(chip_path: String) -> void:
	var screen := SlotSelectionScreen.new()
	screen.chip_path = chip_path
	get_parent().add_child(screen)
	screen.slot_selected.connect(func(idx: int): GameState.assign_chip_to_slot(idx, chip_path))


# Card chips are paid only once a card is chosen; cancelling (or having no card
# that can take the chip) leaves the chip in the shop and the screws untouched.
func _on_card_chip_requested(slot: ShopChipSlot, chip_path: String) -> void:
	var screen := CardChipTargetScreen.new()
	screen.chip_path = chip_path
	get_parent().add_child(screen)
	screen.card_selected.connect(func(idx: int):
		GameState.add_chip_to_card(idx, chip_path)
		slot.complete_purchase())


func _update_screws_label() -> void:
	if screws_label_path.is_empty():
		return
	var lbl := get_node_or_null(screws_label_path) as Label
	if lbl:
		lbl.text = "Screws: %d" % GameState.screws
