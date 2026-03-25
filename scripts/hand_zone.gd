extends Node2D
class_name HandZone

signal card_added_to_hand(card: Card)

@onready var max_hand_width: float = $DummyBackground.size.x
@onready var background: ColorRect = $DummyBackground


var card_interaction_manager: CardInteractionManager

var max_spacing: float  = 200.0
var hand_y: float
var hand_y_offset: float = 20
var screen_margin: float = 20.0
var spread_amount: float = 40.0

var _base_x_positions: Dictionary = {}
var _spread_tweens: Array[Tween] = []
var _drag_insert_index: int = -1
var _drag_spread_tweens: Array[Tween] = []


func _ready() -> void:
	card_interaction_manager = get_parent().get_node("CardInteractionManager")
	max_hand_width = max_hand_width - 2 * screen_margin
	hand_y = background.position.y + hand_y_offset
	update_hand_positions()


func _process(_delta: float) -> void:
	if not card_interaction_manager:
		return
	var dragged: Card = card_interaction_manager.selected_card
	if dragged and dragged.get_parent() == self and dragged.is_dragging:
		var new_index := _compute_insert_index(dragged)
		if new_index != _drag_insert_index:
			_drag_insert_index = new_index
			_apply_drag_spread()
	elif _drag_insert_index != -1:
		_drag_insert_index = -1


func get_cards_in_hand() -> Array[Card]:
	var cards: Array[Card] = []
	for child in get_children():
		if child is Card:
			cards.append(child)
	return cards
	

func get_undragged_cards_in_hand() -> Array[Card]:
	var cards: Array[Card] = []
	for child in get_children():
		if child is Card:
			if not child.is_dragging:
				cards.append(child)
	return cards
	
	
func get_card_index(card: Card) -> int:
	var cards = get_cards_in_hand()
	for i in range(cards.size()):
		if cards[i] == card:
			print(i)
			return i
	return -1


func update_hand_positions() -> void:
	_base_x_positions.clear()
	for t in _drag_spread_tweens:
		if t and t.is_running():
			t.kill()
	_drag_spread_tweens.clear()
	var cards = get_undragged_cards_in_hand()
	var card_count = cards.size()
	var card_size
	if card_count == 0:
		return
	else:
		card_size = cards[0].get_card_size()

	# Ancho con el spacing máximo
	var hand_width: float
	if card_count == 1:
		hand_width = card_size.x
	else:
		hand_width = (card_count - 1) * max_spacing + card_size.x

	# Calcular spacing real
	var spacing: float
	if hand_width <= max_hand_width:
		# Si cabe, usamos spacing_max
		spacing = max_spacing
	else:
		# Si no cabe, ajustamos spacing para encajar justo
		spacing = (max_hand_width - card_size.x) / (card_count - 1)
#
	# Ancho final de la mano
	var hand_total_width = (card_count - 1) * spacing + card_size.x
	var start_x = (max_hand_width - hand_total_width) / 2 + screen_margin + background.position.x
#
	# Posicionar dinámicamente
	var current_x = start_x
	for i in range(card_count):
		var card = cards[i]
		if card != card_interaction_manager.selected_card:
			card.position = Vector2(current_x, hand_y)
			card.z_index = i + 1
			card.card_z_index_before_showing = card.z_index
			current_x += spacing
			card.initial_position_before_showing_card = card.get_card_position()

	
func spread_cards_from(hovered_card: Card) -> void:
	for t in _spread_tweens:
		if t and t.is_running():
			t.kill()
	_spread_tweens.clear()

	var cards = get_undragged_cards_in_hand()
	var hovered_index = cards.find(hovered_card)
	if hovered_index == -1:
		return

	for i in range(cards.size()):
		var card = cards[i]
		if card == hovered_card:
			continue
		if not _base_x_positions.has(card):
			_base_x_positions[card] = card.position.x
		var offset_x = -spread_amount if i < hovered_index else spread_amount
		var t = create_tween()
		t.set_trans(Tween.TRANS_SINE)
		t.set_ease(Tween.EASE_OUT)
		t.tween_property(card, "position:x", _base_x_positions[card] + offset_x, 0.15)
		_spread_tweens.append(t)


func restore_card_spread() -> void:
	for t in _spread_tweens:
		if t and t.is_running():
			t.kill()
	_spread_tweens.clear()

	var cards = get_undragged_cards_in_hand()
	for card in cards:
		if not _base_x_positions.has(card):
			continue
		var t = create_tween()
		t.set_trans(Tween.TRANS_SINE)
		t.set_ease(Tween.EASE_IN)
		t.tween_property(card, "position:x", _base_x_positions[card], 0.15)
		_spread_tweens.append(t)


func _compute_slot_x_positions(count: int, card_width: float) -> Array[float]:
	if count <= 0:
		return []
	var spacing: float = max_spacing
	if count > 1:
		var full_width := (count - 1) * max_spacing + card_width
		if full_width > max_hand_width:
			spacing = (max_hand_width - card_width) / (count - 1)
	var total: float = spacing * max(count - 1, 0) + card_width
	var start_x: float = (max_hand_width - total) / 2.0 + screen_margin + background.position.x
	var result: Array[float] = []
	for i in range(count):
		result.append(start_x + i * spacing)
	return result


func _compute_insert_index(dragged_card: Card) -> int:
	var cards := get_undragged_cards_in_hand()
	var card_width := dragged_card.get_card_size().x
	var positions := _compute_slot_x_positions(cards.size() + 1, card_width)
	if positions.is_empty():
		return 0
	var drag_center_x := dragged_card.global_position.x + card_width / 2.0
	var best_idx := 0
	var best_dist := INF
	for i in range(positions.size()):
		var dist: float = abs(drag_center_x - (positions[i] + card_width / 2.0))
		if dist < best_dist:
			best_dist = dist
			best_idx = i
	return best_idx


func _apply_drag_spread() -> void:
	for t in _drag_spread_tweens:
		if t and t.is_running():
			t.kill()
	_drag_spread_tweens.clear()

	var cards := get_undragged_cards_in_hand()
	if cards.is_empty():
		return

	var card_width := cards[0].get_card_size().x
	var positions := _compute_slot_x_positions(cards.size() + 1, card_width)
	var card_idx := 0
	for slot_idx in range(positions.size()):
		if slot_idx == _drag_insert_index:
			continue
		if card_idx < cards.size():
			var t := create_tween()
			t.set_trans(Tween.TRANS_SINE)
			t.set_ease(Tween.EASE_OUT)
			t.tween_property(cards[card_idx], "position:x", float(positions[slot_idx]), 0.1)
			_drag_spread_tweens.append(t)
			card_idx += 1


func reinsert_card_in_hand(card: Card) -> void:
	for t in _drag_spread_tweens:
		if t and t.is_running():
			t.kill()
	_drag_spread_tweens.clear()

	var other_cards: Array[Card] = []
	for c in get_cards_in_hand():
		if c != card:
			other_cards.append(c)

	var insert_idx: int = clamp(
		_drag_insert_index if _drag_insert_index >= 0 else other_cards.size(),
		0, other_cards.size()
	)

	if insert_idx < other_cards.size():
		move_child(card, get_children().find(other_cards[insert_idx]))
	elif not other_cards.is_empty():
		move_child(card, get_children().find(other_cards[-1]) + 1)

	_drag_insert_index = -1
	_base_x_positions.clear()


func add_card_to_hand(card: Card) -> void:
	card.unhighlight()
	add_child(card)
	card_added_to_hand.emit(card)
	update_hand_positions()
	

func erase_card_from_hand(card: Card) -> void:
	call_deferred("_erase_card_from_hand_deferred", card)

	
#This completely eliminate a card from the hand and the game (destroy effect forever)
func _erase_card_from_hand_deferred(card: Card) -> void:
	if not card in get_cards_in_hand():
		return
	card_interaction_manager.hovered_cards.erase(card)
	remove_child(card)
	card.queue_free()
	update_hand_positions()

func remove_card_from_hand(card: Card) -> void:
	call_deferred("_remove_card_from_hand_deferred", card)

#This just makes the hand be no more part of the HandZone, but it's still there
func _remove_card_from_hand_deferred(card: Card) -> void:
	if not card in get_cards_in_hand():
		return
	remove_child(card)
	update_hand_positions()


func _on_check_z_index_pressed() -> void:
	for c in get_cards_in_hand():
		print(c.z_index)
		
