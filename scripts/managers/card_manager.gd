extends Node
class_name CardManager

@export var basic_punch_attacK_card: PackedScene
@export var multiple_punch_attack_card: PackedScene
@export var basic_defense_card: PackedScene
@export var powered_kick_card: PackedScene
@export var scrap_shield_card: PackedScene
@export var evasive_kick_card: PackedScene
@export var head_shield_card: PackedScene
@export var overloaded_punch_card: PackedScene
var all_cards: Array[Card]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_cards()
	
	
func create_cards():
	all_cards.append(create_basic_punch_attack_card())
	all_cards.append(create_basic_defense_card())
	all_cards.append(create_powered_kick_card())
	all_cards.append(create_evasive_kick_card())

	# Note: head_shield_card not added to default all_cards; use create_head_shield_card() when needed


func create_basic_punch_attack_card():
	var attack_card = basic_punch_attacK_card.instantiate()
	return attack_card
	

func create_multiple_punch_attack_card():
	var multiple_attack_card = multiple_punch_attack_card.instantiate()
	return multiple_attack_card


func create_basic_defense_card():
	var defense_card = basic_defense_card.instantiate()
	return defense_card


func create_powered_kick_card():
	var scene: PackedScene = powered_kick_card
	if scene == null:
		scene = load("res://scenes/cards/powered_kick_card.tscn")
	var card = scene.instantiate()
	return card


func create_scrap_shield_card():
	var scene: PackedScene = scrap_shield_card
	if scene == null:
		scene = load("res://scenes/cards/scrap_shield_card.tscn")
	var card = scene.instantiate()
	return card


func create_evasive_kick_card():
	var scene: PackedScene = evasive_kick_card
	if scene == null:
		scene = load("res://scenes/cards/evasive_kick_card.tscn")
	var card = scene.instantiate()
	return card


func create_head_shield_card():
	var scene: PackedScene = head_shield_card
	if scene == null:
		scene = load("res://scenes/cards/head_shield_card.tscn")
	var card = scene.instantiate()
	return card


func create_overloaded_punch_card():
	var scene: PackedScene = overloaded_punch_card
	if scene == null:
		scene = load("res://scenes/cards/overloaded_punch_card.tscn")
	var card = scene.instantiate()
	return card
