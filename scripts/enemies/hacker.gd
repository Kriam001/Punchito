extends Enemy
class_name Hacker

# Pattern: Disable random slot (once) → Attack → Defend → repeat

func _init() -> void:
	enemy_name = "Hacker"
	enemy_initial_hp = 40
	enemy_attack = 12
	enemy_defend = 15
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.LEG, Types.CardSlotType.LEG]
	var debuff_action = EnemyApplyDebuffAction.new()
	debuff_action.debuff_type = Types.SlotUpgrade.DISABLED
	debuff_action.turns = 0
	intro_pattern = [debuff_action]
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyDefendAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	# Remove all Disabled debuffs from player slots.
	var command_zone = get_parent().get_node_or_null("CommandZone")
	if command_zone:
		for slot in command_zone.get_slots_in_command_zone():
			if slot.has_upgrade(Types.SlotUpgrade.DISABLED):
				slot.remove_upgrade(Types.SlotUpgrade.DISABLED)
	# Deal 10 extra damage to self.
	await enemy_take_damage(10)
