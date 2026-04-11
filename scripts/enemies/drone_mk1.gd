extends Enemy
class_name DroneMk1

# Pattern: Attack → Attack → Defend → repeat

func _init() -> void:
	enemy_name = "Drone Mk.I"
	enemy_initial_hp = 30
	enemy_attack = 8
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.ARM, Types.CardSlotType.LEG]
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyAttackAction.new(),
		EnemyDefendAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(5)
