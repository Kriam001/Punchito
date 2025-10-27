extends Node2D
class_name Slot

var command_card: Card = null
var slot_type: Types.CardSlotType = Types.CardSlotType.NOTHING

@onready var slot_type_label: Label = $SlotTypeLabel
@onready var slot_background: ColorRect = $SlotBackground

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_slot_display()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func update_slot_display() -> void:
	slot_type_label.text = Types.CardSlotType.keys()[slot_type]
	

func get_slot_size() -> Vector2:
	return slot_background.size


func get_slot_position() -> Vector2:
	return slot_background.global_position


func get_command_card() -> Card:
	if command_card:
		return command_card
	else:
		return null
