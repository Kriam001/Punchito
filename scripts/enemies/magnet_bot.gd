extends Enemy
class_name MagnetBot

# Veteran. Pattern: Rewire one of the player's slots for 2 turns → Attack → Attack
# → Defend → repeat. A rewired ARM slot turns into LEG or HEAD, so punches lose
# their slot bonus there.
# Weakness: two punches in a row.

const WEAKNESS_DAMAGE: int = 10


func _init() -> void:
	enemy_name = "Magnet Bot"
	enemy_initial_hp = 50
	enemy_attack = 11
	enemy_defend = 8
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.ARM]
	loop_pattern = [
		EnemyRewireAction.new(2),
		EnemyAttackAction.new(),
		EnemyAttackAction.new(),
		EnemyDefendAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(WEAKNESS_DAMAGE)
