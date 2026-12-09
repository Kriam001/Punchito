extends Enemy
class_name HydraulicPress

# Veteran. Starts the combat with Plating 3 (3 shield at the start of each of its turns).
# Pattern: Attack → CHARGED crush 22 → Defend → repeat.
# The crush takes a turn to charge: complete the weakness combo during that
# turn to interrupt it, or get ready to block it.
# Weakness: punch then kick.

const PLATING: int = 3
const CRUSH_DAMAGE: int = 22
const WEAKNESS_DAMAGE: int = 10


func _init() -> void:
	enemy_name = "Hydraulic Press"
	enemy_initial_hp = 55
	enemy_attack = 9
	enemy_defend = 8
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.LEG]
	var crush := EnemyAttackAction.new()
	crush.damage = CRUSH_DAMAGE
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyChargedAction.new(crush),
		EnemyDefendAction.new(),
	]


func _ready() -> void:
	super._ready()
	add_status(PlatingStatus.new(PLATING))


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(WEAKNESS_DAMAGE)
