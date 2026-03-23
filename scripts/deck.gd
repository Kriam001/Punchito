extends Node
class_name Deck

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
	for i in range(3):
		var attack_card = card_manager.create_basic_punch_attack_card()
		cards_in_deck.append(attack_card)
	"""
	for i in range(1):
		var multiple_attack_card = card_manager.create_multiple_punch_attack_card()
		cards_in_deck.append(multiple_attack_card)
	"""
	for i in range(3):
		var defense_card = card_manager.create_basic_defense_card()
		cards_in_deck.append(defense_card)
	for i in range(3):
		var powered_kick = card_manager.create_powered_kick_card()
		cards_in_deck.append(powered_kick)
	for i in range(3):
		var evasive_kick = card_manager.create_evasive_kick_card()
		cards_in_deck.append(evasive_kick)
	for i in range(2):
		var head_shield = card_manager.create_head_shield_card()
		cards_in_deck.append(head_shield)
	for i in range(3):
		var scrap_shield = card_manager.create_scrap_shield_card()
		cards_in_deck.append(scrap_shield)
	print("Mazo creado con %s cartas" % cards_in_deck.size())
	
func shuffle_deck():
	if cards_in_deck:
		cards_in_deck.shuffle()
		print("Mazo barajado")
	else:
		print("Mazo vacio. No se puede barajar")

func draw_card():
	if cards_in_deck.is_empty():
		print("El mazo está vacío!")
		return
	if hand_zone.get_cards_in_hand().size() >= player.player_max_hand_cards:
		print("Mano llena!")
		return
	var card_instance = cards_in_deck.pop_front() # roba la primera carta
	hand_zone.add_card_to_hand(card_instance)
	

func draw_cards(amount: int) -> void:
	for i in range(amount):
		draw_card()
	print("Se han intentado robar %s cartas"%amount)
