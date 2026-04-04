extends Node
class_name Deck

signal pile_counts_changed(draw_count: int, discard_count: int)

var card_manager: CardManager
var hand_zone: HandZone
var cards_in_deck: Array[Card]
var cards_in_discard_pile: Array[Card]
var player: Player

func _ready() -> void:
	card_manager = get_parent().get_node("CardManager")
	hand_zone = get_parent().get_node("HandZone")
	player = get_parent().get_node("Player")
	create_deck()

func create_deck():
	cards_in_deck.clear()
	if GameState.is_initialized():
		for path in GameState.deck_card_scenes:
			var card: Card = load(path).instantiate()
			card.scene_path = path
			cards_in_deck.append(card)
	else:
		for i in range(2):
			cards_in_deck.append(card_manager.create_basic_punch_attack_card())
			cards_in_deck.append(card_manager.create_multiple_punch_attack_card())
			cards_in_deck.append(card_manager.create_basic_defense_card())
			cards_in_deck.append(card_manager.create_powered_kick_card())
			cards_in_deck.append(card_manager.create_scrap_shield_card())
			cards_in_deck.append(card_manager.create_evasive_kick_card())
			cards_in_deck.append(card_manager.create_head_shield_card())
			cards_in_deck.append(card_manager.create_overloaded_punch_card())
			cards_in_deck.append(card_manager.create_counterattack_card())
			cards_in_deck.append(card_manager.create_echo_kick_card())
		# Save the starting deck to GameState so it persists across scene reloads
		var paths: Array[String] = []
		for card in cards_in_deck:
			paths.append(card.scene_path)
		GameState.set_deck(paths)
	print("Mazo creado con %s cartas" % cards_in_deck.size())
	pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())
	
func discard_hand() -> void:
	var cards := hand_zone.get_cards_in_hand()
	var discarded := false
	for card in cards:
		if card.is_buffered:
			continue
		hand_zone.remove_child(card)
		cards_in_discard_pile.append(card)
		discarded = true
	if discarded:
		pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())
	hand_zone.update_hand_positions()


func shuffle_deck():
	if cards_in_deck:
		cards_in_deck.shuffle()
		print("Mazo barajado")
	else:
		print("Mazo vacio. No se puede barajar")

func reshuffle_discard_into_deck() -> void:
	cards_in_deck.append_array(cards_in_discard_pile)
	cards_in_discard_pile.clear()
	cards_in_deck.shuffle()
	print("Pila de descarte barajada de vuelta al mazo")
	pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())


func draw_card() -> bool:
	if cards_in_deck.is_empty():
		if cards_in_discard_pile.is_empty():
			print("El mazo y la pila de descarte están vacíos!")
			return false
		reshuffle_discard_into_deck()
	if hand_zone.get_cards_in_hand().size() >= player.player_max_hand_cards:
		print("Maximum hand size reached.")
		return false
	var card_instance = cards_in_deck.pop_front()
	pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())
	await hand_zone.add_card_to_hand_animated(card_instance, Vector2(100, 665))
	return true


func draw_cards(amount: int) -> void:
	for i in range(amount):
		if not await draw_card():
			break
	print("Se han intentado robar %s cartas" % amount)
