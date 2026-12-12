extends Node2D
class_name HandZone

signal card_added_to_hand(card: Card)

@onready var max_hand_width: float = $DummyBackground.size.x
@onready var background: ColorRect = $DummyBackground


var card_interaction_manager: CardInteractionManager

var max_spacing: float = 200.0
var hand_y: float
var hand_y_offset: float = 20
var screen_margin: float = 20.0
var spread_margin: float = 15.0

var _base_x_positions: Dictionary = {}
var _spread_tweens: Array[Tween] = []
var _drag_insert_index: int = -1
var _last_valid_insert_index: int = -1
var _pre_drag_child_index: int = -1


func _ready() -> void:
	card_interaction_manager = get_parent().get_node("CardInteractionManager")
	max_hand_width = max_hand_width - 2 * screen_margin
	hand_y = background.position.y + hand_y_offset
	update_hand_positions()


func _process(_delta: float) -> void:
	if not card_interaction_manager:
		return
	var dragged: Card = card_interaction_manager.selected_card
	if dragged and dragged.is_dragging:
		# In the hand's own space: the hand is drawn scaled (combat_ui.tscn).
		var card_center_y := to_local(dragged.global_position).y + dragged.get_card_size().y / 2.0
		var hand_center_y := background.position.y + background.size.y / 2.0
		if abs(card_center_y - hand_center_y) <= background.size.y:
			var new_index := _compute_insert_index(dragged)
			if new_index != _drag_insert_index:
				_drag_insert_index = new_index
				_last_valid_insert_index = new_index
				_apply_drag_spread()
		else:
			if _drag_insert_index != -1:
				_drag_insert_index = -1
				restore_card_spread()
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


func update_hand_positions(duration: float = 0.0) -> void:
	_base_x_positions.clear()
	_drag_insert_index = -1
	_last_valid_insert_index = -1
	for t in _spread_tweens:
		if t and t.is_running():
			t.kill()
	_spread_tweens.clear()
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
			var target_pos: Vector2 = Vector2(current_x, hand_y)
			card.z_index = i + 1
			card.card_z_index_before_showing = card.z_index
			current_x += spacing
			if duration > 0.0:
				# Store target x so hover-spread has correct base mid-animation
				_base_x_positions[card] = target_pos.x
				# Kill card's own show/hide tween to avoid position conflicts
				if card.tween and card.tween.is_running():
					card.tween.kill()
				card.card_being_showed = false
				var c: Card = card
				var t := create_tween()
				t.set_trans(Tween.TRANS_SINE)
				t.set_ease(Tween.EASE_OUT)
				t.tween_property(c, "position", target_pos, duration)
				t.tween_callback(func():
					c.initial_position_before_showing_card = c.get_card_position()
					c.unhighlight()
				)
				_spread_tweens.append(t)
			else:
				card.position = target_pos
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

	var gap_half: float = cards[0].get_card_size().x / 2.0 + spread_margin
	for i in range(cards.size()):
		var card = cards[i]
		if card == hovered_card:
			continue
		if not _base_x_positions.has(card):
			_base_x_positions[card] = card.position.x
		var offset_x: float = - gap_half if i < hovered_index else gap_half
		var t = create_tween()
		t.set_trans(Tween.TRANS_SINE)
		t.set_ease(Tween.EASE_OUT)
		t.tween_property(card, "position:x", _base_x_positions[card] + offset_x, AnimationConfig.t(0.15))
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


func _compute_insert_index(dragged_card: Card) -> int:
	var cards := get_undragged_cards_in_hand()
	var card_width := dragged_card.get_card_size().x
	var drag_center_x := to_local(dragged_card.global_position).x + card_width / 2.0
	for i in range(cards.size()):
		var base_x: float = _base_x_positions.get(cards[i], cards[i].position.x)
		if drag_center_x < base_x + card_width / 2.0:
			return i
	return cards.size()


func _apply_drag_spread() -> void:
	for t in _spread_tweens:
		if t and t.is_running():
			t.kill()
	_spread_tweens.clear()

	var cards := get_undragged_cards_in_hand()
	if cards.is_empty():
		return

	var gap_half: float = cards[0].get_card_size().x / 2.0 + spread_margin
	for i in range(cards.size()):
		if not _base_x_positions.has(cards[i]):
			_base_x_positions[cards[i]] = cards[i].position.x
		var offset_x: float = - gap_half if i < _drag_insert_index else gap_half
		var t := create_tween()
		t.set_trans(Tween.TRANS_SINE)
		t.set_ease(Tween.EASE_OUT)
		t.tween_property(cards[i], "position:x", _base_x_positions[cards[i]] + offset_x, AnimationConfig.t(0.1))
		_spread_tweens.append(t)


func save_pre_drag_index(card: Card) -> void:
	if card.get_parent() == self:
		_pre_drag_child_index = get_children().find(card)
	else:
		_pre_drag_child_index = -1
	_recalculate_base_positions()


func _recalculate_base_positions() -> void:
	_base_x_positions.clear()
	var cards = get_undragged_cards_in_hand()
	var card_count = cards.size()
	if card_count == 0:
		return
	var card_size = cards[0].get_card_size()
	var hand_width: float = (card_count - 1) * max_spacing + card_size.x if card_count > 1 else card_size.x
	var spacing: float = max_spacing if hand_width <= max_hand_width else (max_hand_width - card_size.x) / (card_count - 1)
	var hand_total_width: float = (card_count - 1) * spacing + card_size.x
	var current_x: float = (max_hand_width - hand_total_width) / 2 + screen_margin + background.position.x
	for c in cards:
		_base_x_positions[c] = current_x
		current_x += spacing


func reinsert_card_in_hand(card: Card) -> void:
	for t in _spread_tweens:
		if t and t.is_running():
			t.kill()
	_spread_tweens.clear()

	var other_cards: Array[Card] = []
	for c in get_cards_in_hand():
		if c != card:
			other_cards.append(c)

	var fallback_idx: int
	if _last_valid_insert_index >= 0:
		fallback_idx = _last_valid_insert_index
	elif _pre_drag_child_index >= 0:
		fallback_idx = 0
		for c in other_cards:
			if get_children().find(c) < _pre_drag_child_index:
				fallback_idx += 1
	else:
		fallback_idx = other_cards.size()
	var insert_idx: int = clamp(
		_drag_insert_index if _drag_insert_index >= 0 else fallback_idx,
		0, other_cards.size()
	)

	if insert_idx < other_cards.size():
		var ref_child_idx: int = get_children().find(other_cards[insert_idx])
		var card_child_idx: int = get_children().find(card)
		if card_child_idx < ref_child_idx:
			move_child(card, ref_child_idx - 1)
		else:
			move_child(card, ref_child_idx)
	elif not other_cards.is_empty():
		move_child(card, get_child_count() - 1)

	_drag_insert_index = -1
	_last_valid_insert_index = -1
	_pre_drag_child_index = -1
	_base_x_positions.clear()


func purge_card_animated(card: Card) -> Tween:
	AudioManager.play_sfx("purge")
	card.set_interaction_enabled(false)
	if card.get_parent() != self:
		card.reparent(self, true)
	card.z_index = 999
	var start_rotation: float = card.rotation_degrees
	var t := create_tween()
	# Phase 1: white flash
	t.tween_property(card, "modulate", Color(5.0, 5.0, 5.0, 1.0), AnimationConfig.PURGE_FLASH_DURATION)
	# Phase 2: impact beat — scale up and tilt slightly
	t.tween_property(card, "scale", Vector2(1.15, 1.15), AnimationConfig.PURGE_IMPACT_DURATION)
	t.parallel().tween_property(card, "rotation_degrees", start_rotation + 8.0, AnimationConfig.PURGE_IMPACT_DURATION)
	# Phase 3: shatter collapse — shrink to zero, spin, fade out
	t.tween_property(card, "scale", Vector2.ZERO, AnimationConfig.PURGE_COLLAPSE_DURATION).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(card, "rotation_degrees", start_rotation - 30.0, AnimationConfig.PURGE_COLLAPSE_DURATION)
	t.parallel().tween_property(card, "modulate", Color(5.0, 5.0, 5.0, 0.0), AnimationConfig.PURGE_COLLAPSE_DURATION)
	t.tween_callback(card.queue_free)
	return t


func discard_card_animated(card: Card, discard_pile_center: Vector2) -> Tween:
	AudioManager.play_sfx("card_discard")
	card.set_interaction_enabled(false)
	# Reparent to hand_zone so it renders above everything during the flight
	if card.get_parent() != self:
		card.reparent(self)
	card.z_index = 999
	var t := create_tween()
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(card, "scale", Vector2(0.3, 0.3), AnimationConfig.DISCARD_DURATION)
	t.parallel().tween_property(card, "position",
		to_local(discard_pile_center) - card.get_card_size() * 0.15,
		AnimationConfig.DISCARD_DURATION)
	t.tween_callback(func():
		if is_instance_valid(card):
			if card.get_parent():
				card.get_parent().remove_child(card)
			card.scale = Vector2.ONE
	)
	return t


func add_card_to_hand(card: Card) -> void:
	card.unhighlight()
	add_child(card)
	card_added_to_hand.emit(card)
	update_hand_positions()


func add_card_to_hand_animated(card: Card, from_center: Vector2) -> void:
	AudioManager.play_sfx("card_draw")
	card.unhighlight()
	add_child(card)
	card.set_interaction_enabled(false)
	card_added_to_hand.emit(card)
	update_hand_positions()
	var target_pos: Vector2 = card.position
	card.position = to_local(from_center) - card.get_card_size() / 2.0   # from_center is global
	card.z_index = 999
	var t := create_tween()
	t.set_trans(Tween.TRANS_SINE)
	t.set_ease(Tween.EASE_OUT)
	t.tween_property(card, "position", target_pos, AnimationConfig.t(0.2))
	await t.finished
	if not is_instance_valid(card):
		return
	card.z_index = get_cards_in_hand().size()
	card.initial_position_before_showing_card = card.get_card_position()
	card.set_interaction_enabled(true)
	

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
