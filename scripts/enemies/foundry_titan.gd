extends Enemy
class_name FoundryTitan

# Champion. Starts the combat with Plating 3.
# Pattern: Burn a random slot → Attack → CHARGED molten slam 22 → Defend → repeat.
# Weakness: kick then punch. It cuts a charge in progress and puts out every burn.

const PLATING: int = 3
const BURN_STACKS: int = 2
const SLAM_DAMAGE: int = 22
const WEAKNESS_DAMAGE: int = 12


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


func on_weakness_combo_triggered() -> void:
	var command_zone = get_parent().get_node_or_null("CommandZone")
	if command_zone:
		for slot in command_zone.get_slots_in_command_zone():
			if slot.has_upgrade(Types.SlotUpgrade.BURNED):
				slot.remove_upgrade(Types.SlotUpgrade.BURNED)
				slot.burn_amount = 0
	await enemy_take_damage(WEAKNESS_DAMAGE)
