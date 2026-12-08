extends Enemy
class_name DroneMk1

# Pattern: Attack → Heavy attack → Defend → repeat.
# Weakness: an arm attack followed by a kick (Powered Kick also chains off ARM).


func _init() -> void:
	enemy_name = "Drone Mk.I"
	enemy_initial_hp = 32
	enemy_attack = 8
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.LEG]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 9
	loop_pattern = [
		EnemyAttackAction.new(),
		heavy_attack,
		EnemyDefendAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(6)
