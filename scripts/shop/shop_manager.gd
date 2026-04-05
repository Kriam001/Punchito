extends Node
class_name ShopManager

# All chip script paths available in the shop pool.
const ALL_CHIP_SCRIPTS: Array[String] = [
	"res://scripts/chips/slot_chips/efficiency_chip.gd",
	"res://scripts/chips/slot_chips/defensive_chip.gd",
	"res://scripts/chips/slot_chips/recall_chip.gd",
	"res://scripts/chips/slot_chips/rainbow_chip.gd",
	"res://scripts/chips/slot_chips/offensive_chip.gd",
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
	# Defer so all sibling nodes have run their _ready first.
	call_deferred("_populate_cards")
	call_deferred("_populate_chips")
	call_deferred("_setup_ui")


func _populate_cards() -> void:
	var available: Array = CardManager.ALL_CARD_SCENES.duplicate()
	available.shuffle()
	for i in range(card_slots.size()):
		if card_slots[i].is_empty():
			continue
		var slot: ShopCardSlot = get_node(card_slots[i])
		if i < available.size():
			var card: Card = load(available[i]).instantiate()
			card.scene_path = available[i]
			slot.populate(card)


func _setup_ui() -> void:
	if not screws_label_path.is_empty():
		var lbl := get_node_or_null(screws_label_path) as Label
		if lbl:
			lbl.text = "Screws: %d" % GameState.screws
	if not leave_button_path.is_empty():
		var btn := get_node_or_null(leave_button_path) as Button
		if btn:
			btn.pressed.connect(_on_leave_pressed)


func _on_leave_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")


func _populate_chips() -> void:
	var available: Array = ALL_CHIP_SCRIPTS.duplicate()
	available.shuffle()
	for i in range(chip_slots.size()):
		if chip_slots[i].is_empty():
			continue
		var slot: ShopChipSlot = get_node(chip_slots[i])
		if i < available.size():
			var chip: SlotChip = load(available[i]).new()
			slot.populate(chip)
