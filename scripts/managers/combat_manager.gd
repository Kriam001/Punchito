extends Node

var is_player_turn: bool = false
var is_enemy_turn: bool = false
var combat_active: bool = false

# Fallback when the combat scene is opened directly (not from the map).
const DEFAULT_ENEMY_SCENE := "res://scenes/enemies/dummy_bot.tscn"
const ENEMY_SPAWN_POSITION := Vector2(880, 208)


signal combat_ended(result)

@onready var deck: Deck
@onready var score_manager: ScoreManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	deck = get_parent().get_node("Deck")
	score_manager = get_parent().get_node("ScoreManager")
	score_manager.end_player_turn.connect(_on_player_end_turn)
	score_manager.end_enemy_turn.connect(_on_enemy_end_turn)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_player_end_turn() -> void:
	is_player_turn = false


func _on_enemy_end_turn() -> void:
	is_enemy_turn = false


func combat_loop() -> void:
	# Main combat loop runs mientras `combat_active` sea true. `end_combat()` lo pondrá a false.
	while combat_active:
		#Player's turn start
		await start_player_turn()

		# Burn damage at the start of the turn can kill the player.
		var player_after_burn: Player = get_parent().get_node("Player")
		if player_after_burn.player_current_hp <= 0:
			end_combat("defeat")
			break

		var player_turn: Player = get_parent().get_node("Player")
		if player_turn.has_status("Stunned"):
			# Stunned: the player skips the whole turn (no cards were drawn).
			is_player_turn = false
			player_turn.float_status_text("STUNNED", StunnedStatus.STUN_COL)
			await get_tree().create_timer(AnimationConfig.t(1.0)).timeout
		else:
			#Waits for player to execute the commands by pressing the button
			await wait_for_player_end_turn()

		await deck.discard_hand()
		# The player's statuses count down at the end of their turn.
		var player_ending: Player = get_parent().get_node("Player")
		player_ending.end_turn()
		# Enemy Thorns can kill the player during their own turn.
		if player_ending.player_current_hp <= 0:
			end_combat("defeat")
			break
		# Disabled slots count down once the player's turn is over, so a lock of
		# N turns blocks exactly the next N player turns.
		_process_slot_disabled_ticks()

		# Reset the riposte flag — it captured whether the enemy hurt the player
		# last turn. Clear it now so next turn starts fresh, and the enemy's
		# upcoming attack can set it again.
		var player_node: Player = get_parent().get_node("Player")
		player_node.reset_riposte()

		#Small delay between player and enemy turns
		# If the enemy was killed during the player's sequence, make the delay 0 so death finalizes immediately
		var enemy_node = null
		if get_parent() and get_parent().has_node("Enemy"):
			enemy_node = get_parent().get_node("Enemy")
		var delay_time := 0.5
		if enemy_node and enemy_node.has_method("is_pending_death") and enemy_node.is_pending_death():
			delay_time = 0.0
		if not is_inside_tree():
			return
		await get_tree().create_timer(delay_time).timeout

		# If combat ended while the player was resolving (enemy died etc.), stop this iteration
		if not combat_active:
			break

		# After the player's sequence finishes, if the enemy has pending_death (HP reached 0 during the player's actions)
		# finalize the enemy death now before starting the enemy turn.
		if enemy_node:
			# Prefer an explicit pending flag, fallback to hp check
			var should_finalize_death := false
			if enemy_node.has_method("is_pending_death"):
				should_finalize_death = enemy_node.is_pending_death()
			elif enemy_node.has_method("is_dead"):
				should_finalize_death = enemy_node.is_dead()
			if should_finalize_death:
				# finalize death and end combat
				await enemy_node.enemy_die()
				await _process_chip_victory()
				end_combat("victory")
				break

		# Start enemy turn only if combat still active and enemy valid
		start_enemy_turn()
		#Now waits for the enemy to perform their attack
		await wait_for_enemy_end_turn()

		# Check if the player died from enemy attacks this turn
		var player_check: Player = get_parent().get_node("Player")
		if player_check.player_current_hp <= 0:
			end_combat("defeat")
			break

		# The player's Thorns can kill the enemy during its own turn.
		var enemy_after: Enemy = get_parent().get_node_or_null("Enemy")
		if enemy_after and enemy_after.is_pending_death():
			await enemy_after.enemy_die()
			await _process_chip_victory()
			end_combat("victory")
			break
		
		
func start_player_turn() -> void:
	print("Comienza el turno del jugador.")
	is_player_turn = true
	score_manager.reset_turn_executions()
	AnimationConfig.reset()
	var player: Player = get_parent().get_node("Player")
	# Pending statuses start, shield resets (unless Fortified), Plating…
	player.begin_turn()
	await _process_slot_chip_turn_start()
	await score_manager.process_turn_start_burn()
	if player.has_status("Stunned"):
		return
	await deck.draw_cards(5 + player.extra_draw_cards + player.take_next_turn_draw())


func _process_slot_chip_turn_start() -> void:
	var command_zone = get_parent().get_node("CommandZone")
	for slot in command_zone.get_slots_in_command_zone():
		if slot.equipped_chip:
			await slot.equipped_chip.on_turn_start(slot)


# Lets chips react to winning the combat (e.g. Repair Kit heals).
func _process_chip_victory() -> void:
	var player: Player = get_parent().get_node("Player")
	for chip in player.active_chips:
		await chip.on_combat_victory(player)


func _process_slot_disabled_ticks() -> void:
	var command_zone = get_parent().get_node("CommandZone")
	for slot in command_zone.get_slots_in_command_zone():
		slot.tick_disabled()
		slot.tick_rewire()


func start_enemy_turn() -> void:
	print("Comienza el turno del enemigo.")
	is_enemy_turn = true

#Waits for the moment the loop ends when the execute button is pressed
func wait_for_player_end_turn() -> void:
	while is_player_turn:
		if not is_inside_tree():
			return
		await get_tree().process_frame


#Waits for the enemy to perform all actions
func wait_for_enemy_end_turn() -> void:
	await score_manager.process_all_enemy_commands()
	while is_enemy_turn:
		if not is_inside_tree():
			return
		await get_tree().process_frame


func _spawn_enemy() -> void:
	# The map decides the opponent (each combat node has its own enemy; the Hacker is the boss).
	var path: String = GameState.current_enemy_scene
	if path.is_empty():
		path = DEFAULT_ENEMY_SCENE
	var enemy: Enemy = load(path).instantiate()
	enemy.name = "Enemy"
	enemy.position = ENEMY_SPAWN_POSITION
	get_parent().add_child(enemy)


func _on_start_combat_button_pressed() -> void:
	# Create default slots for the combat (HEAD, LEG, ARM) and clear any existing ones
	var slot_manager = get_parent().get_node("SlotManager")
	var command_zone = get_parent().get_node("CommandZone")

	# Remove existing slots in the command zone
	var existing_slots = command_zone.get_slots_in_command_zone()
	for s in existing_slots:
		s.queue_free()

	# Randomize slot order each combat
	# Slot layout of the run's character (characters.gd).
	var slot_order: Array = GameState.get_slot_layout()
	for t in slot_order:
		var slot = slot_manager.create_slot(t)
		command_zone.add_slot_to_command_zone(slot)
	

	# Apply slot chips from GameState (bought in the shop).
	var created_slots = command_zone.get_slots_in_command_zone()
	for i in range(min(created_slots.size(), GameState.slot_chip_assignments.size())):
		var chip_path: String = GameState.slot_chip_assignments[i]
		if not chip_path.is_empty():
			created_slots[i].plug_chip(load(chip_path).new())

	_spawn_enemy()
	deck.shuffle_deck()
	# Mark combat active and start the loop
	if not combat_active:
		combat_active = true
		combat_loop()


func restore_time_scale_after_delay() -> void:
	await get_tree().create_timer(AnimationConfig.SLOW_MO_DURATION, true, false, true).timeout
	Engine.time_scale = 1.0


func end_combat(result: String = "victory") -> void:
	# Stop the combat loop and emit a signal for other systems
	print("Combat ended:", result)
	combat_active = false
	emit_signal("combat_ended", result)
