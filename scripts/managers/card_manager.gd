extends Node
class_name CardManager

@export var BasicPunchAttackCard: PackedScene
var all_cards: Array[Card]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_cards()
	
func create_cards():
	all_cards.append(create_basic_punch_attack_card())
	#all_cards.append(create_defense_card())

func create_basic_punch_attack_card():
	var attack_card = BasicPunchAttackCard.instantiate()
	#attack_card.set_script(load("res://scripts/cards/attack_card.gd"))
	return attack_card

#func create_defense_card():
	#var defense_card = CardScene.instantiate()
	#defense_card.set_script(load("res://scripts/cards/defense_card.gd"))
	#return defense_card
