extends Enemy
class_name GlitchBot

# Normal enemy. Pattern: Attack → Evade → Attack → repeat.
# Evade makes the next attack card the player executes miss completely
# (and it doesn't count for the weakness combo), so it pays to open the
# turn with a cheap card or a defense.
# Weakness: kick then headbutt.


func _init() -> void:
	enemy_name = "Glitch Bot"
	enemy_initial_hp = 30
	enemy_attack = 8
	enemy_defend = 5
	weakness_combo = [Types.CardSlotType.LEG, Types.CardSlotType.HEAD]
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyApplyStatusAction.new(func(): return EvadeStatus.new(1)),
		EnemyAttackAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(6)
