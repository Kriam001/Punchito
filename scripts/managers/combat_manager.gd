extends Node

var is_player_turn: bool = false
var is_enemy_turn: bool = false

@onready var deck: Deck
@onready var score_manager: ScoreManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	deck = get_parent().get_node("Deck")
	score_manager = get_parent().get_node("ScoreManager")
	score_manager.end_player_turn.connect(_on_player_end_turn)
	score_manager.end_enemy_turn.connect(_on_enemy_end_turn)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_end_turn() -> void:
	is_player_turn = false


func _on_enemy_end_turn() -> void:
	is_enemy_turn = false


func combat_loop() -> void:
	while true:
		#Player's turn start
		start_player_turn()
		
		#Waits for player to execute the commands by pressing the button
		await wait_for_player_end_turn()
		
		
		#Small delay between player and enemy turns
		await get_tree().create_timer(0.5).timeout
		
		
		#Now starts enemy's turn
		start_enemy_turn()
		
		#Now waits for the enemy to perform their attack
		await wait_for_enemy_end_turn()
		

func start_player_turn() -> void:
	print("Comienza el turno del jugador.")
	is_player_turn = true
	deck.draw_cards(3)


func start_enemy_turn() -> void:
	print("Comienza el turno del enemigo.")
	is_enemy_turn = true

#Waits for the moment the loop ends when the execute button is pressed
func wait_for_player_end_turn() -> void:
	while is_player_turn:
		await get_tree().process_frame


#Waits for the enemy to perform all actions
func wait_for_enemy_end_turn() -> void:
	await score_manager.process_all_enemy_commands()
	while is_enemy_turn:
		await get_tree().process_frame


func _on_start_combat_button_pressed() -> void:
	# Create default slots for the combat (HEAD, LEG, ARM) and clear any existing ones
	var slot_manager = get_parent().get_node("SlotManager")
	var command_zone = get_parent().get_node("CommandZone")

	# Remove existing slots in the command zone
	var existing_slots = command_zone.get_slots_in_command_zone()
	for s in existing_slots:
		s.queue_free()

	# Desired order: HEAD, LEG, ARM
	var slot_order = [Types.CardSlotType.HEAD, Types.CardSlotType.LEG, Types.CardSlotType.ARM]
	for t in slot_order:
		var slot = slot_manager.create_slot(t)
		command_zone.add_slot_to_command_zone(slot)

	deck.shuffle_deck()
	combat_loop()
