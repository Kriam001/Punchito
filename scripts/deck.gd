extends Node
class_name Deck

signal pile_counts_changed(draw_count: int, discard_count: int)

var card_manager: CardManager
var hand_zone: HandZone
var cards_in_deck: Array[Card]
var cards_in_discard_pile: Array[Card]
var player: Player

# Center of the discard pile visual — cards animate toward this point.
const DISCARD_PILE_CENTER := Vector2(1180.0, 665.0)
# Center of the draw pile visual (cards are drawn from here).
const DRAW_PILE_CENTER := Vector2(100.0, 665.0)

# Where add_card_to_combat puts a card.
enum Pile { DRAW, DISCARD }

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
		for i in range(3):
			cards_in_deck.append(card_manager.create_basic_defense_card())
			cards_in_deck.append(card_manager.create_basic_punch_attack_card())
		for i in range(2):
			cards_in_deck.append(card_manager.create_powered_kick_card())
			cards_in_deck.append(card_manager.create_headbutt_card())
		# Save the starting deck to GameState so it persists across scene reloads
		var paths: Array[String] = []
		for card in cards_in_deck:
			paths.append(card.scene_path)
		GameState.set_deck(paths)
	print("Mazo creado con %s cartas" % cards_in_deck.size())
	pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())
	
func discard_hand() -> void:
	var cards := hand_zone.get_cards_in_hand()
	var discarded_any: bool = false
	for card in cards:
		if card.is_buffered or card.is_temp_buffered:
			continue
		discarded_any = true
		cards_in_discard_pile.append(card)
		await hand_zone.discard_card_animated(card, DISCARD_PILE_CENTER).finished
	if discarded_any:
		pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())
	# Temp buffer only protects for one turn — clear it so the card discards normally next turn.
	for card in hand_zone.get_cards_in_hand():
		card.is_temp_buffered = false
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
	await hand_zone.add_card_to_hand_animated(card_instance, DRAW_PILE_CENTER)
	return true


func draw_cards(amount: int) -> void:
	for i in range(amount):
		if not await draw_card():
			break
	print("Se han intentado robar %s cartas" % amount)


# ── Cards added during a combat (Scrap from enemies…) ────────────────────────

# Adds `count` copies of a card to the draw pile (at random places) or to the
# discard pile, for THIS combat only: GameState's deck isn't touched, so the cards
# are gone when the combat ends. A copy flies from `from` (default: the enemy)
# to the pile. Returns the cards added.
#   deck.add_card_to_combat("res://scenes/cards/scrap/rusted_scrap_card.tscn", Deck.Pile.DISCARD, 2)
func add_card_to_combat(scene_path: String, pile: Pile = Pile.DISCARD, count: int = 1, from: Vector2 = Vector2.INF) -> Array[Card]:
	var added: Array[Card] = []
	if count <= 0:
		return added
	var scene: PackedScene = load(scene_path)
	if scene == null:
		push_warning("add_card_to_combat: can't load %s" % scene_path)
		return added
	if from == Vector2.INF:
		from = _default_fly_origin()
	var target: Vector2 = DRAW_PILE_CENTER if pile == Pile.DRAW else DISCARD_PILE_CENTER
	for i in range(count):
		var card: Card = scene.instantiate()
		card.scene_path = scene_path
		if pile == Pile.DRAW:
			cards_in_deck.insert(randi_range(0, cards_in_deck.size()), card)
		else:
			cards_in_discard_pile.append(card)
		added.append(card)
		await _fly_card_to_pile(scene, from, target)
	pile_counts_changed.emit(cards_in_deck.size(), cards_in_discard_pile.size())
	return added


func _default_fly_origin() -> Vector2:
	var enemy := get_parent().get_node_or_null("Enemy")
	if enemy is Enemy and is_instance_valid(enemy.enemy_sprite):
		return CombatFX.sprite_rect(enemy.enemy_sprite).get_center()
	return get_viewport().get_visible_rect().size / 2.0


# A display-only copy pops up at `from` and shrinks into the pile.
func _fly_card_to_pile(scene: PackedScene, from: Vector2, to: Vector2) -> void:
	var host := get_parent()
	var ghost: Card = scene.instantiate()
	host.add_child(ghost)
	ghost.set_interaction_enabled(false)
	ghost.z_index = 900
	var half := ghost.get_card_size() / 2.0
	ghost.scale = Vector2(0.3, 0.3)
	ghost.global_position = from - half * 0.3
	var t := ghost.create_tween()
	t.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(ghost, "scale", Vector2(0.75, 0.75), AnimationConfig.t(0.18))
	t.parallel().tween_property(ghost, "global_position", from - half * 0.75, AnimationConfig.t(0.18))
	t.tween_interval(AnimationConfig.t(0.25))
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(ghost, "scale", Vector2(0.25, 0.25), AnimationConfig.t(0.3))
	t.parallel().tween_property(ghost, "global_position", to - half * 0.25, AnimationConfig.t(0.3))
	t.tween_property(ghost, "modulate:a", 0.0, AnimationConfig.t(0.08))
	await t.finished
	ghost.queue_free()
