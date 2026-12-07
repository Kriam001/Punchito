extends Enemy
class_name DummyBot

# Pattern: Attack → Defend → repeat (10 each).


func _init() -> void:
	enemy_name = "Dummy Bot"
	enemy_initial_hp = 100
	enemy_attack = 10
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.ARM, Types.CardSlotType.ARM]
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyDefendAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(10)
