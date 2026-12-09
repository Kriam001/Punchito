extends Node
class_name CardManager

# Cards that form the starting deck — excluded from reward and shop pools.
const STARTER_CARD_SCENES: Array = [
	"res://scenes/cards/arm/ability/basic_defense_card.tscn",
	"res://scenes/cards/arm/attack/basic_punch_attack_card.tscn",
	"res://scenes/cards/leg/attack/powered_kick_card.tscn",
	"res://scenes/cards/head/attack/headbutt_card.tscn",
]

const ALL_CARD_SCENES: Array = [
	"res://scenes/cards/arm/attack/swift_strike_card.tscn",
	"res://scenes/cards/arm/attack/basic_punch_attack_card.tscn",
	"res://scenes/cards/arm/attack/multiple_punch_attack_card.tscn",
	"res://scenes/cards/arm/ability/basic_defense_card.tscn",
	"res://scenes/cards/leg/attack/powered_kick_card.tscn",
	"res://scenes/cards/head/ability/scrap_shield_card.tscn",
	"res://scenes/cards/leg/attack/evasive_kick_card.tscn",
	"res://scenes/cards/head/ability/head_shield_card.tscn",
	"res://scenes/cards/arm/attack/overloaded_punch_card.tscn",
	"res://scenes/cards/arm/attack/counterattack_card.tscn",
	"res://scenes/cards/leg/attack/echo_kick_card.tscn",
	"res://scenes/cards/head/attack/headbutt_card.tscn",
	"res://scenes/cards/accesory/ability/dumbell_lift_card.tscn",
	"res://scenes/cards/arm/attack/jab_card.tscn",
	"res://scenes/cards/arm/attack/hook_card.tscn",
	"res://scenes/cards/arm/attack/uppercut_card.tscn",
	"res://scenes/cards/arm/ability/guard_up_card.tscn",
	"res://scenes/cards/leg/attack/knee_strike_card.tscn",
	"res://scenes/cards/leg/ability/quick_step_card.tscn",
	"res://scenes/cards/arm/attack/one_two_card.tscn",
	"res://scenes/cards/arm/attack/piston_punch_card.tscn",
	"res://scenes/cards/arm/attack/charged_jab_card.tscn",
	"res://scenes/cards/arm/ability/iron_guard_card.tscn",
	"res://scenes/cards/leg/ability/echo_step_card.tscn",
	"res://scenes/cards/accesory/ability/spare_battery_card.tscn",
	"res://scenes/cards/arm/attack/haymaker_card.tscn",
	"res://scenes/cards/arm/ability/steel_wall_card.tscn",
	"res://scenes/cards/arm/attack/titan_fist_card.tscn",
	"res://scenes/cards/leg/attack/sweep_card.tscn",
	"res://scenes/cards/leg/attack/low_kick_card.tscn",
	"res://scenes/cards/leg/ability/sidestep_card.tscn",
	"res://scenes/cards/leg/ability/springboard_card.tscn",
	"res://scenes/cards/leg/attack/tornado_kick_card.tscn",
	"res://scenes/cards/leg/ability/phantom_step_card.tscn",
	"res://scenes/cards/head/ability/battle_plan_card.tscn",
	"res://scenes/cards/head/ability/analyze_card.tscn",
	"res://scenes/cards/head/ability/reboot_card.tscn",
	"res://scenes/cards/head/ability/overclock_card.tscn",
	"res://scenes/cards/head/ability/mastermind_card.tscn",
	"res://scenes/cards/accesory/ability/steel_plating_card.tscn",
	"res://scenes/cards/accesory/ability/spiked_knuckles_card.tscn",
	"res://scenes/cards/accesory/ability/reactor_core_card.tscn",
]

# Scrap cards (Card.CardSubtype.SCRAP): junk that enemies add during a combat.
# Kept out of ALL_CARD_SCENES so they never show up in rewards or the shop;
# the debug card list shows them.
const SCRAP_CARD_SCENES: Array = [
	"res://scenes/cards/scrap/rusted_scrap_card.tscn",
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
var headbutt_card: PackedScene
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
	card.scene_path = "res://scenes/cards/arm/attack/basic_punch_attack_card.tscn"
	return card


func create_multiple_punch_attack_card():
	var card = multiple_punch_attack_card.instantiate()
	card.scene_path = "res://scenes/cards/arm/attack/multiple_punch_attack_card.tscn"
	return card


func create_basic_defense_card():
	var card = basic_defense_card.instantiate()
	card.scene_path = "res://scenes/cards/arm/ability/basic_defense_card.tscn"
	return card


func create_powered_kick_card():
	var scene: PackedScene = powered_kick_card
	if scene == null:
		scene = load("res://scenes/cards/leg/attack/powered_kick_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/leg/attack/powered_kick_card.tscn"
	return card


func create_scrap_shield_card():
	var scene: PackedScene = scrap_shield_card
	if scene == null:
		scene = load("res://scenes/cards/head/ability/scrap_shield_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/head/ability/scrap_shield_card.tscn"
	return card


func create_evasive_kick_card():
	var scene: PackedScene = evasive_kick_card
	if scene == null:
		scene = load("res://scenes/cards/leg/attack/evasive_kick_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/leg/attack/evasive_kick_card.tscn"
	return card


func create_head_shield_card():
	var scene: PackedScene = head_shield_card
	if scene == null:
		scene = load("res://scenes/cards/head/ability/head_shield_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/head/ability/head_shield_card.tscn"
	return card


func create_overloaded_punch_card():
	var scene: PackedScene = overloaded_punch_card
	if scene == null:
		scene = load("res://scenes/cards/arm/attack/overloaded_punch_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/arm/attack/overloaded_punch_card.tscn"
	return card


func create_counterattack_card():
	var scene: PackedScene = counterattack_card
	if scene == null:
		scene = load("res://scenes/cards/arm/attack/counterattack_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/arm/attack/counterattack_card.tscn"
	return card


func create_echo_kick_card():
	var scene: PackedScene = echo_kick_card
	if scene == null:
		scene = load("res://scenes/cards/leg/attack/echo_kick_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/leg/attack/echo_kick_card.tscn"
	return card


func create_swift_strike_card():
	var card = load("res://scenes/cards/arm/attack/swift_strike_card.tscn").instantiate()
	card.scene_path = "res://scenes/cards/arm/attack/swift_strike_card.tscn"
	return card


func create_dumbell_lift_card():
	var card = load("res://scenes/cards/accesory/ability/dumbell_lift_card.tscn").instantiate()
	card.scene_path = "res://scenes/cards/accesory/ability/dumbell_lift_card.tscn"
	return card


func create_headbutt_card():
	var scene: PackedScene = headbutt_card
	if scene == null:
		scene = load("res://scenes/cards/head/attack/headbutt_card.tscn")
	var card = scene.instantiate()
	card.scene_path = "res://scenes/cards/head/attack/headbutt_card.tscn"
	return card
