extends Enemy
class_name DummyBot

# Pattern: Attack → Defend → repeat.
# Regular opponent on the run map, so it is kept light (player HP carries over).


func _init() -> void:
	enemy_name = "Dummy Bot"
	enemy_initial_hp = 30
	enemy_attack = 5
	enemy_defend = 5
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.ARM, Types.CardSlotType.ARM]
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyDefendAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(10)
