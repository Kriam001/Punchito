extends Node
class_name CardInteractionManager

var preselected_card: Card = null
var selected_card: Card = null
var dragged_card: Card = null
var hovered_cards: Array[Card] = []
var is_a_card_being_dragged: bool = false
var _hover_blocked: bool = false

var hand_zone: HandZone
var command_zone: CommandZone

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_zone = get_parent().get_node("HandZone")
	command_zone = get_parent().get_node("CommandZone")
	hand_zone.card_added_to_hand.connect(_on_card_added_to_hand)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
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
				if c.is_card_in_hand() and not is_a_card_being_dragged:
					c.show_card_in_hand()
					hand_zone.spread_cards_from(c)
			else:
				c.unhighlight()
				

func _on_card_added_to_hand(card: Card) -> void:
	if card == null:
		return
	if not card.card_hovered.is_connected(_on_card_hovered):
		card.card_hovered.connect(_on_card_hovered)
	if not card.card_unhovered.is_connected(_on_card_unhovered):
		card.card_unhovered.connect(_on_card_unhovered)
	if not card.card_drag_started.is_connected(_on_card_drag_started):
		card.card_drag_started.connect(_on_card_drag_started)
	if not card.card_drag_ended.is_connected(_on_card_drag_ended):
		card.card_drag_ended.connect(_on_card_drag_ended)


func _on_card_hovered(card: Card) -> void:
	if _hover_blocked and card.current_slot == null:
		return
	hovered_cards.append(card)
	var top_card = get_top_card(hovered_cards)
	preselect_card(top_card)


func _on_card_unhovered(card: Card) -> void:
	hovered_cards.erase(card)
	if _hover_blocked and card.current_slot == null:
		return
	card.unhighlight()
	var top_card = get_top_card(hovered_cards)
	preselect_card(top_card)
	if card.is_card_in_hand() and card.card_being_showed and not is_a_card_being_dragged:
		card.hide_showed_card_in_hand()
		if top_card == null:
			hand_zone.restore_card_spread()
	
	
func _on_card_drag_started(card: Card) -> void:
	selected_card = card
	is_a_card_being_dragged = true
	hand_zone.save_pre_drag_index(card)
	if card.current_slot:
		card.current_slot.command_card = null
	if card.release_zone.is_in_group("SlotZone"):
		card.highlight2()
	else:
		card.highlight()
	
	
func _on_card_drag_ended(card: Card) -> void:
	if card.release_zone and card.release_zone.is_in_group("SlotZone"):
		var slot: Slot = card.release_zone.get_parent().get_parent()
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
		if card.get_parent() != hand_zone:
			card.reparent(hand_zone)
		hand_zone.reinsert_card_in_hand(card)
		card.current_slot = null
	else:
		if card.get_parent() != hand_zone:
			card.reparent(hand_zone)
		hand_zone.reinsert_card_in_hand(card)
		card.current_slot = null
	selected_card = null
	card.unhighlight()
	is_a_card_being_dragged = false
	hand_zone.update_hand_positions(0.2)
	if card.current_slot == null:
		for c in hovered_cards:
			c.unhighlight()
		hovered_cards.clear()
		preselected_card = null
		_hover_blocked = true
		await get_tree().create_timer(0.5).timeout
		_hover_blocked = false
