extends Enemy
class_name Welder

# Pattern: Burn a random slot → Attack → Attack → repeat.
# Burn hurts at the start of the turn and only goes out if no card is executed
# in that slot, so the player has to choose between using the slot or cooling it.
# Weakness: kick then punch.

const BURN_STACKS: int = 2
const WEAKNESS_DAMAGE: int = 6


func _init() -> void:
	enemy_name = "Welder"
	enemy_initial_hp = 38
	enemy_attack = 7
	enemy_defend = 6
	weakness_combo = [Types.CardSlotType.LEG, Types.CardSlotType.ARM]
	var burn_action := EnemyApplyDebuffAction.new()
	burn_action.debuff_type = Types.SlotUpgrade.BURNED
	burn_action.burn_amount = BURN_STACKS
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 9
	loop_pattern = [
		burn_action,
		EnemyAttackAction.new(),
		heavy_attack,
	]


func on_weakness_combo_triggered() -> void:
	# The torch sputters out: every burning slot is extinguished.
	var command_zone = get_parent().get_node_or_null("CommandZone")
	if command_zone:
		for slot in command_zone.get_slots_in_command_zone():
			if slot.has_upgrade(Types.SlotUpgrade.BURNED):
				slot.remove_upgrade(Types.SlotUpgrade.BURNED)
				slot.burn_amount = 0
	await enemy_take_damage(WEAKNESS_DAMAGE)
