extends Node
class_name CardInteractionManager

var preselected_card: Card = null
var selected_card: Card = null
var dragged_card: Card = null
var hovered_cards: Array[Card] = []
var is_a_card_being_dragged: bool = false

var hand_zone: HandZone
var command_zone: CommandZone

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_zone = get_parent().get_node("HandZone")
	command_zone = get_parent().get_node("CommandZone")
	hand_zone.card_added_to_hand.connect(_on_card_added_to_hand)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func get_top_card(cards: Array[Card]) -> Card:
	# Filtrar nodos válidos
	var valid_cards = []
	for c in cards:
		if c and c.is_inside_tree():
			valid_cards.append(c)
			
	if valid_cards.is_empty():
		return null
		
	var top_card: Card = valid_cards[0]
	for c in valid_cards:
		if c.z_index > top_card.z_index:
			top_card = c
	return top_card


func preselect_card(card: Card) -> void:
	print("Preselect card: ", card)
	preselected_card = card
	
	#Esto es importante para que espere un frame completo hasta que todos los eventos de
	#_on_card_hovered() se hayan llevado a cabo y solo haga los cambios visuales una vez
	#que la carta correcta haya sido preseleccionada
	await get_tree().process_frame
	#if card != preselected_card:
		#return
	if preselected_card:
		for c in hovered_cards:
			if c == preselected_card:
				c.highlight() 
				if c.is_card_in_hand() and not c.card_being_showed and not is_a_card_being_dragged:
					print("Z_index antes ", preselected_card.z_index)
					c.show_card_in_hand()
					print("Z_index despues ", preselected_card.z_index)
			else:
				c.unhighlight()
				

func _on_card_added_to_hand(card: Card) -> void:
	if card == null:
		return
	card.card_hovered.connect(_on_card_hovered)
	card.card_unhovered.connect(_on_card_unhovered)
	card.card_drag_started.connect(_on_card_drag_started)
	card.card_drag_ended.connect(_on_card_drag_ended)


func _on_card_hovered(card: Card) -> void:
	hovered_cards.append(card)
	var top_card = get_top_card(hovered_cards)
	print("Hovered cards: ", hovered_cards)
	print("Hovered cards z_index: ")
	for c in hovered_cards:
		print(c.z_index)
	preselect_card(top_card)
	print("Top card z_index ", top_card.z_index)


func _on_card_unhovered(card: Card) -> void:
	hovered_cards.erase(card)
	card.unhighlight()
	var top_card = get_top_card(hovered_cards)
	preselect_card(top_card)
	if card.is_card_in_hand() and card.card_being_showed and not is_a_card_being_dragged:
		card.hide_showed_card_in_hand()
	
	
func _on_card_drag_started(card: Card) -> void:
	selected_card = card
	is_a_card_being_dragged = true
	if card.current_slot:
		card.current_slot.command_card = null
	if card.release_zone.is_in_group("SlotZone"):
		card.highlight2()
	else:
		card.highlight()
	hand_zone.update_hand_positions()
	
	
func _on_card_drag_ended(card: Card) -> void:
	if card.release_zone and card.release_zone.is_in_group("SlotZone"):
		var slot: Slot = card.release_zone.get_parent()
		var slot_index: int = command_zone.get_slot_index(slot)

		card.reparent(slot)
		
		var slot_global_pos: Vector2 = slot.global_position
		var slot_size: Vector2 = slot.get_slot_size()
		var card_size: Vector2 = card.get_card_size()
		
		card.global_position = slot_global_pos + (slot_size / 2) - (card_size / 2)
		card.z_index = 100
		card.current_slot = slot
		slot.command_card = card
		
		print("Carta jugada: ", card.card_name, " -> Colocada en slot indice: ", slot_index)
		
	elif card.release_zone and card.release_zone.is_in_group("HandZone"):
		card.reparent(hand_zone)
		print("Devuelta a la mano")
	else:
		card.reparent(hand_zone)
		print("Zona desconocida o fuera de zona")
	selected_card = null
	card.unhighlight()
	is_a_card_being_dragged = false
	hand_zone.update_hand_positions()
