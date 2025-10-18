extends Node

var is_player_turn: bool = false

@onready var deck: Deck
@onready var score_manager: ScoreManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	deck = get_parent().get_node("Deck")
	score_manager = get_parent().get_node("ScoreManager")
	score_manager.end_player_turn.connect(_on_player_end_turn)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_end_turn() -> void:
	is_player_turn = false


func combat_loop() -> void:
	while true:
		start_player_turn()
		
		await wait_for_player_end_turn()
		
		print("Comienza el turno del enemigo, aqui hacer algo")
		

func start_player_turn() -> void:
	print("Comienza el turno del jugador.")
	is_player_turn = true
	deck.draw_cards(3)


func wait_for_player_end_turn() -> void:
	while is_player_turn:
		await get_tree().process_frame


func _on_start_combat_button_pressed() -> void:
	deck.shuffle_deck()
	combat_loop()
