extends Enemy
class_name DummyBot

# Pattern: Attack → Defend → Heavy attack → repeat.
# Easiest regular opponent (it can show up in the first map column).
# Weakness: two arm attacks in a row.


func _init() -> void:
	enemy_name = "Dummy Bot"
	enemy_initial_hp = 34
	enemy_attack = 6
	enemy_defend = 5
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.ARM]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 7
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyDefendAction.new(),
		heavy_attack,
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(6)
