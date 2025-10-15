extends Node2D
class_name Slot

var command_card: Card

@onready var slot_background: ColorRect = $SlotBackground

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func get_slot_size() -> Vector2:
	return slot_background.size


func get_slot_position() -> Vector2:
	return slot_background.global_position


func set_command_card(card) -> void:
	command_card = card
