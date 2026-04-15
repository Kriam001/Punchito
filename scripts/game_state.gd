extends Node

# Persists the player's deck across scene reloads as a list of scene paths.
# Empty means "use the default starting deck".
var deck_card_scenes: Array[String] = []
# Global / player chips (e.g. ProcessingUnitChip). Applied to the player node.
var owned_chips: Array[String] = []
# Slot chip assignments indexed by slot position (3 slots). "" means no chip.
var slot_chip_assignments: Array[String] = ["", "", ""]

# Currency used in the shop.
var screws: int = 0

# Player HP carried between combats. -1 means uninitialised (use full HP).
var player_hp: int = -1

# Permanent strength bonus accumulated across combats (e.g. from Combo Breaker Chip).
var permanent_strength: int = 0


func is_initialized() -> bool:
	return deck_card_scenes.size() > 0


func set_deck(scenes: Array[String]) -> void:
	deck_card_scenes = scenes.duplicate()


func add_card(scene_path: String) -> void:
	deck_card_scenes.append(scene_path)


func add_chip(script_path: String) -> void:
	owned_chips.append(script_path)


func assign_chip_to_slot(slot_idx: int, script_path: String) -> void:
	if slot_idx >= 0 and slot_idx < slot_chip_assignments.size():
		slot_chip_assignments[slot_idx] = script_path


func reset() -> void:
	deck_card_scenes = []
	owned_chips = []
	slot_chip_assignments = ["", "", ""]
	screws = 0
	player_hp = -1
	permanent_strength = 0
