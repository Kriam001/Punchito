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


func _ready() -> void:
	# Defer so all sibling ShopCardSlot / ShopChipSlot nodes have run their _ready first.
	call_deferred("_populate_cards")
	call_deferred("_populate_chips")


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
