extends Enemy
class_name FoundryTitan

# Champion. Starts the combat with Plating 3.
# Pattern: Burn a random slot → Attack → CHARGED molten slam 22 → Defend → repeat.
# Weakness: kick then punch (Exposed and stagger; a full bar stuns it and cuts a charge).

const PLATING: int = 3
const BURN_STACKS: int = 2
const SLAM_DAMAGE: int = 22


func _init() -> void:
	enemy_name = "Foundry Titan"
	enemy_initial_hp = 85
	enemy_attack = 11
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.LEG, Types.CardSlotType.ARM]
	var burn_action := EnemyApplyDebuffAction.new()
	burn_action.debuff_type = Types.SlotUpgrade.BURNED
	burn_action.burn_amount = BURN_STACKS
	var slam := EnemyAttackAction.new()
	slam.damage = SLAM_DAMAGE
	loop_pattern = [
		burn_action,
		EnemyAttackAction.new(),
		EnemyChargedAction.new(slam),
		EnemyDefendAction.new(),
	]


func _ready() -> void:
	super._ready()
	add_status(PlatingStatus.new(PLATING))
