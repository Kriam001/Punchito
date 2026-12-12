extends Node2D
class_name CommandZone

signal slot_added_to_command_zone(slot: Slot)

var card_interaction_manager: CardInteractionManager
var deck: Deck
var player: Player

@onready var max_command_zone_width: float = $CommandZoneRect.size.x
@onready var background: ColorRect = $CommandZoneRect

var max_spacing: float  = 400.0
var command_zone_y: float
var command_zone_y_offset: float = -12   # Slots sit high: their chip ports and status badges go below them.
var screen_margin: float = 20.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_interaction_manager = get_parent().get_node("CardInteractionManager")
	deck = get_parent().get_node("Deck")
	player = get_parent().get_node("Player")
	max_command_zone_width = max_command_zone_width - 2 * screen_margin
	command_zone_y = background.position.y + command_zone_y_offset
	update_command_zone_positions()


func get_slots_in_command_zone() -> Array[Slot]:
	var slots: Array[Slot] = []
	for child in get_children():
		if child is Slot:
			slots.append(child)
	return slots


func get_command_cards_in_slots() -> Array[Card]:
	var command_cards: Array[Card] = []
	var slots: Array[Slot] = get_slots_in_command_zone()
	for slot in slots:
		if slot.get_command_card():
			var command_card: Card = slot.get_command_card()
			command_cards.append(command_card)
	return command_cards


func get_slot_index(slot: Slot) -> int:
	var slots = get_slots_in_command_zone()
	for i in range(slots.size()):
		if slots[i] == slot:
			return i
	return -1
	
	
func update_command_zone_positions() -> void:
	var slots = get_slots_in_command_zone()
	var slot_count = slots.size()
	var slot_size
	if slot_count == 0:
		return
	else:
		slot_size = slots[0].get_slot_size()

	# Ancho con el spacing máximo
	var command_zone_width: float
	if slot_count == 1:
		command_zone_width = slot_size.x
	else:
		command_zone_width = (slot_count - 1) * max_spacing + slot_size.x

	# Calcular spacing real
	var spacing: float
	if command_zone_width <= max_command_zone_width:
		# Si cabe, usamos spacing_max
		spacing = max_spacing
	else:
		# Si no cabe, ajustamos spacing para encajar justo
		spacing = (max_command_zone_width - slot_size.x) / (slot_count - 1)
#
	# Ancho final de la mano
	var command_zone_total_width = (slot_count - 1) * spacing + slot_size.x
	var start_x = (max_command_zone_width - command_zone_total_width) / 2 + screen_margin + background.position.x
#
	# Posicionar dinámicamente
	var current_x = start_x
	for i in range(slot_count):
		var slot = slots[i]
		slot.position = Vector2(current_x, command_zone_y)
		slot.z_index = i
		current_x += spacing


func add_slot_to_command_zone(slot: Slot) -> void:
	if get_slots_in_command_zone().size() >= player.player_max_slots:
		print("Maximos slots permitidos!")
		return
	add_child(slot)
	slot_added_to_command_zone.emit(slot)
	update_command_zone_positions()


func discard_command_cards() -> void:
	var hand_zone: HandZone = get_parent().get_node("HandZone")
	var slots = get_slots_in_command_zone()
	for slot in slots:
		var command_card = slot.get_command_card()
		if command_card:
			var from_center: Vector2 = command_card.global_position + command_card.get_card_screen_size() / 2.0
			slot.command_card = null
			command_card.current_slot = null
			if command_card.purge or command_card.combat_purge:
				command_card.reparent(hand_zone, true)
				await hand_zone.purge_card_animated(command_card).finished
			elif command_card.is_recalled:
				command_card.is_recalled = false
				command_card.is_temp_buffered = true
				slot.remove_child(command_card)
				await hand_zone.add_card_to_hand_animated(command_card, from_center)
			else:
				# Reparent to hand_zone (keeping global position) so the card
				# stays in the scene tree and its discard animation is visible.
				command_card.reparent(hand_zone, true)
				deck.cards_in_discard_pile.append(command_card)
				await hand_zone.discard_card_animated(command_card, deck.DISCARD_PILE_CENTER).finished
	print("Se han descartado los comandos en los slots")
	print(deck.cards_in_discard_pile)
	deck.pile_counts_changed.emit(deck.cards_in_deck.size(), deck.cards_in_discard_pile.size())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_released("left_click") && card_interaction_manager.dragged_card:
		print("Una carta ha sido soltada en la zona de comandos")
