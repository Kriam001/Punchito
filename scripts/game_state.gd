extends Node

# Persists the player's deck across scene reloads as a list of scene paths.
# Empty means "use the default starting deck".
var deck_card_scenes: Array[String] = []
var owned_chips: Array[String] = []

# Currency used in the shop.
var screws: int = 0


func is_initialized() -> bool:
	return deck_card_scenes.size() > 0


func set_deck(scenes: Array[String]) -> void:
	deck_card_scenes = scenes.duplicate()


func add_card(scene_path: String) -> void:
	deck_card_scenes.append(scene_path)


func add_chip(script_path: String) -> void:
	owned_chips.append(script_path)


func reset() -> void:
	deck_card_scenes = []
	owned_chips = []
	screws = 0
