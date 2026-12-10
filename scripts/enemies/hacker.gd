extends Enemy
class_name Hacker

# Champion. Pattern: Disable a random slot for 2 turns → Attack → CHARGED hit 20
# → Defend → repeat.
# The lock covers two player turns, so the charging turn is usually played with
# a slot down: complete the weakness combo then to stun it and cut the charge.
# Weakness: headbutt then kick — doable with only two free slots.

const DISABLE_TURNS: int = 2
const CHARGED_DAMAGE: int = 20


func _init() -> void:
	enemy_name = "Hacker"
	enemy_initial_hp = 75
	enemy_attack = 13
	enemy_defend = 12
	weakness_combo = [Types.CardSlotType.HEAD, Types.CardSlotType.LEG]
	var debuff_action := EnemyApplyDebuffAction.new()
	debuff_action.debuff_type = Types.SlotUpgrade.DISABLED
	debuff_action.turns = DISABLE_TURNS
	var big_hit := EnemyAttackAction.new()
	big_hit.damage = CHARGED_DAMAGE
	loop_pattern = [
		debuff_action,
		EnemyAttackAction.new(),
		EnemyChargedAction.new(big_hit),
		EnemyDefendAction.new(),
	]
