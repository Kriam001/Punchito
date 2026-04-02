extends Node
class_name CardManager

const ALL_CARD_SCENES: Array = [
	"res://scenes/cards/basic_punch_attack_card.tscn",
	"res://scenes/cards/multiple_punch_attack_card.tscn",
	"res://scenes/cards/basic_defense_card.tscn",
	"res://scenes/cards/powered_kick_card.tscn",
	"res://scenes/cards/scrap_shield_card.tscn",
	"res://scenes/cards/evasive_kick_card.tscn",
	"res://scenes/cards/head_shield_card.tscn",
	"res://scenes/cards/overloaded_punch_card.tscn",
	"res://scenes/cards/counterattack_card.tscn",
	"res://scenes/cards/echo_kick_card.tscn",
]

@export var basic_punch_attacK_card: PackedScene
@export var multiple_punch_attack_card: PackedScene
@export var basic_defense_card: PackedScene
@export var powered_kick_card: PackedScene
@export var scrap_shield_card: PackedScene
@export var evasive_kick_card: PackedScene
@export var head_shield_card: PackedScene
@export var overloaded_punch_card: PackedScene
@export var counterattack_card: PackedScene
@export var echo_kick_card: PackedScene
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
	var card = basic_punch_attacK_card.instantiate()
	card.scene_path = "res://scenes/cards/basic_punch_attack_card.tscn"
	return card


func create_multiple_punch_attack_card():
	var card = multiple_punch_attack_card.instantiate()
	card.scene_path = "res://scenes/cards/multiple_punch_attack_card.tscn"
	return card


func create_basic_defense_card():
	var card = basic_defense_card.instantiate()
	card.scene_path = "res://scenes/cards/basic_defense_card.tscn"
	return card


func create_powered_kick_card():
	var scene: PackedScene = powered_kick_card
	if scene == null:
		scene = load("res://scenes/cards/powered_kick_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/powered_kick_card.tscn"
	return card


func create_scrap_shield_card():
	var scene: PackedScene = scrap_shield_card
	if scene == null:
		scene = load("res://scenes/cards/scrap_shield_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/scrap_shield_card.tscn"
	return card


func create_evasive_kick_card():
	var scene: PackedScene = evasive_kick_card
	if scene == null:
		scene = load("res://scenes/cards/evasive_kick_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/evasive_kick_card.tscn"
	return card


func create_head_shield_card():
	var scene: PackedScene = head_shield_card
	if scene == null:
		scene = load("res://scenes/cards/head_shield_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/head_shield_card.tscn"
	return card


func create_overloaded_punch_card():
	var scene: PackedScene = overloaded_punch_card
	if scene == null:
		scene = load("res://scenes/cards/overloaded_punch_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/overloaded_punch_card.tscn"
	return card


func create_counterattack_card():
	var scene: PackedScene = counterattack_card
	if scene == null:
		scene = load("res://scenes/cards/counterattack_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/counterattack_card.tscn"
	return card


func create_echo_kick_card():
	var scene: PackedScene = echo_kick_card
	if scene == null:
		scene = load("res://scenes/cards/echo_kick_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/echo_kick_card.tscn"
	return card
