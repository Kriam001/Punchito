extends Enemy
class_name SparkPlug

# Normal enemy. Pattern: Attack → Short-circuit the player → Heavy attack → repeat.
# Short-circuit lasts the player's next turn: cards can't go in a slot of their
# own type, so ARM cards only fit in the free (NOTHING) slot that turn.
# Weakness: punch then headbutt.


func _init() -> void:
	enemy_name = "Spark Plug"
	enemy_initial_hp = 32
	enemy_attack = 7
	enemy_defend = 6
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.HEAD]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 8
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyApplyStatusAction.new(func(): return ShortCircuitStatus.new(1), true),
		heavy_attack,
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(6)
