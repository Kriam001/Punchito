extends Node
class_name SlotManager

@export var SlotScene: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	

func create_slot(type: Types.CardSlotType) -> Slot:
	var slot = SlotScene.instantiate()
	slot.slot_type = type
	return slot
