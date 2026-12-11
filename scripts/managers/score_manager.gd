extends Node
class_name ScoreManager

@onready var damage_label: Label = $DamageLabel
@onready var shield_label: Label = $ShieldLabel

signal end_player_turn()
signal end_enemy_turn()
signal executions_changed(remaining: int, total: int)

var command_zone: CommandZone
var deck: Deck
var player: Player

var _enemy_cache: Enemy = null
var enemy: Enemy:
	get:
		if not is_instance_valid(_enemy_cache):
			_enemy_cache = get_parent().get_node_or_null("Enemy")
		return _enemy_cache

var damage: int = 0
var force: int = 0
var uppercut_bonus: int = 0
var shield: int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_score()
	command_zone = get_parent().get_node("CommandZone")
	deck = get_parent().get_node("Deck")
	player = get_parent().get_node("Player")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	

#Debug functions
func add_damage(amount: int = 1) -> void:
	damage += amount
	update_score()
	

func add_shield(amount: int = 1) -> void:
	shield += amount
	update_score()
	

func update_score() -> void:
	damage_label.text = str(damage)
	shield_label.text = str(shield)


func reset_score() -> void:
	damage = 0
	shield = 0
	update_score()


func _on_button_pressed() -> void:
	add_damage(10)
	add_shield(10)
	

#Real functional functions
func process_all_player_commands() -> bool:
	for card in command_zone.get_command_cards_in_slots():
		card.set_interaction_enabled(false)
	var slots: Array[Slot] = command_zone.get_slots_in_command_zone()

	# Collect filled slots and determine if this is a free (split-second only) execution.
	var filled_slots: Array[Slot] = []
	for slot in slots:
		if slot.get_command_card():
			filled_slots.append(slot)

	var is_free: bool = filled_slots.size() > 0
	for slot in filled_slots:
		if not slot.get_command_card().is_split_second:
			is_free = false
			break

	# Mark opener / finisher / node context on each card.
	# Reset first: cards are reused across turns, so flags from a previous sequence must not linger.
	for slot in filled_slots:
		var c: Card = slot.get_command_card()
		c.is_opener = false
		c.is_finisher = false
		c.is_node = false
	if filled_slots.size() > 0:
		filled_slots[0].get_command_card().is_opener = true
		filled_slots[filled_slots.size() - 1].get_command_card().is_finisher = true
	for i in range(1, filled_slots.size() - 1):
		filled_slots[i].get_command_card().is_node = true

	var previous_card: Card = null
	for slot in slots:
		var card: Card = slot.get_command_card()
		if not card:
			continue

		# Remember the slot state BEFORE this card runs.
		var had_powered_before: bool = slot.has_upgrade(Types.SlotUpgrade.POWERED)

		# Provide context about the previously executed card to each card.
		card.set_previous_executed_card(previous_card)

		# Calculate total executions:
		# - An empowered card fires twice by itself.
		# - A powered slot doubles whatever the card fires.
		# - Both together = 2 × 2 = 4 executions.
		var base_executions: int = 2 if card.is_empowered or card.temp_empowered else 1
		var total_executions: int = base_executions * (2 if had_powered_before else 1)
		# Chips like Overload make every execution trigger extra times.
		if slot.equipped_chip:
			total_executions *= 1 + slot.equipped_chip.extra_executions

		enemy.current_card_type = card.card_type
		for i in range(total_executions):
			enemy.damage_dealt_this_card = false
			if slot.equipped_chip:
				await slot.equipped_chip.on_before_card_executed(slot, card)
			await process_single_command(card)
			AnimationConfig.sequence_speed *= AnimationConfig.SEQUENCE_SPEEDUP_RATE
			if slot.equipped_chip:
				await slot.equipped_chip.on_card_executed(slot, card)
		slot.was_used_this_turn = true
		if slot.equipped_chip:
			await slot.equipped_chip.on_slot_finished(slot, card)

		if had_powered_before:
			slot.remove_upgrade(Types.SlotUpgrade.POWERED)

		# After all executions for this slot, mark this card as the previous for the next slot.
		previous_card = card

	# Clear burn on slots that weren't used this turn, then reset tracking.
	for slot in slots:
		if slot.has_upgrade(Types.SlotUpgrade.BURNED) and not slot.was_used_this_turn:
			slot.remove_upgrade(Types.SlotUpgrade.BURNED)
			slot.burn_amount = 0
	for slot in slots:
		slot.was_used_this_turn = false

	# Echo phase — re-execute any echo cards after the full sequence completes.
	for slot in filled_slots:
		var card: Card = slot.get_command_card()
		if card and card.is_echo:
			enemy.damage_dealt_this_card = false
			enemy.current_card_type = card.card_type
			await process_single_command(card)

	# Empowered "for this sequence" (Card.empower_next_card) wears off now.
	for slot in filled_slots:
		var card: Card = slot.get_command_card()
		if card:
			card.temp_empowered = false

	# Check combos — progress persists across sequences until the enemy turn.
	var played_sequence: Array = []
	for slot in filled_slots:
		played_sequence.append(slot.get_command_card().card_type)
	_check_combos(played_sequence)

	await command_zone.discard_command_cards()

	return is_free


func _check_combos(sequence: Array) -> void:
	if sequence.is_empty():
		return
	# Future: iterate player chips and call chip.on_combo_triggered(sequence, player, enemy)


func process_turn_start_burn() -> void:
	var slots: Array[Slot] = command_zone.get_slots_in_command_zone()
	for slot in slots:
		if slot.has_upgrade(Types.SlotUpgrade.BURNED):
			await slot.play_burn_animation()
			await player.player_take_burn_damage(slot.burn_amount)


func process_single_command(card: Card) -> void:
	var tween: Tween = card.pulse_card()
	await tween.finished

	print("Carta comando jugada: ", card.card_name)
	print("PRUEBA DE LLAMAR AL EFECTO DE LA CARTA")
	await card.card_special_effect(player, enemy)
	card.times_used += 1
	card.update_card_display()


func process_all_enemy_commands() -> void:
	enemy.reset_combo_progress()
	enemy.reset_combo()
	await enemy.perform_action()
	end_enemy_turn.emit()
	

var is_executing: bool = false
var normal_executions_per_turn: int = 1
var _normal_executions_remaining: int = 1


# Adds (or removes) GO uses per turn. The uses left this turn change at once too,
# so a chip picked up mid-turn (Parallel Processor) can be used straight away.
func change_executions_per_turn(delta: int) -> void:
	normal_executions_per_turn = maxi(1, normal_executions_per_turn + delta)
	_normal_executions_remaining = clampi(_normal_executions_remaining + delta, 0, normal_executions_per_turn)
	executions_changed.emit(_normal_executions_remaining, normal_executions_per_turn)


func reset_turn_executions() -> void:
	_normal_executions_remaining = normal_executions_per_turn
	executions_changed.emit(_normal_executions_remaining, normal_executions_per_turn)


func _on_process_commands_button_pressed() -> void:
	if is_executing:
		return
	# Ignore the button outside the player's turn (before combat starts, during the enemy turn...).
	var combat_manager := get_parent().get_node_or_null("CombatManager")
	if combat_manager and not combat_manager.is_player_turn:
		return
	is_executing = true
	AudioManager.play_sfx("go_button")
	# Peek at whether this will be a free execution before running animations,
	# so pips can dim immediately when the button is pressed.
	var filled_slots: Array[Slot] = []
	for slot in command_zone.get_slots_in_command_zone():
		if slot.get_command_card():
			filled_slots.append(slot)

	# Nothing to execute and nothing in hand — player is stuck, end the turn.
	if filled_slots.is_empty() and deck.hand_zone.get_cards_in_hand().is_empty():
		end_player_turn.emit()
		is_executing = false
		return

	var will_be_free := filled_slots.size() > 0
	for slot in filled_slots:
		if not slot.get_command_card().is_split_second:
			will_be_free = false
			break
	if not will_be_free and filled_slots.size() > 0:
		_normal_executions_remaining -= 1
		executions_changed.emit(_normal_executions_remaining, normal_executions_per_turn)

	var is_free := await process_all_player_commands()
	var enemy_dead := enemy != null and enemy.is_pending_death()
	if enemy_dead or (not is_free and _normal_executions_remaining <= 0):
		end_player_turn.emit()
	is_executing = false
