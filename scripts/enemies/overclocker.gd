extends Enemy
class_name Overclocker

# Veteran. Pattern: Attack → Momentum 4 → Attack (12 + 4)
# → Weakened on the player for 2 turns (their attacks deal 25 % less) → repeat.
# Weakness: headbutt then punch.

const MOMENTUM: int = 4
const WEAKNESS_DAMAGE: int = 10


func _init() -> void:
	enemy_name = "Overclocker"
	enemy_initial_hp = 56
	enemy_attack = 10
	enemy_defend = 8
	weakness_combo = [Types.CardSlotType.HEAD, Types.CardSlotType.ARM]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 12
	loop_pattern = [
		EnemyAttackAction.new(),
		# Momentum for 2 of its turns: this one (no attack) and the next, so the
		# intention already shows the boosted attack while the player plans.
		EnemyApplyStatusAction.new(func(): return MomentumStatus.new(MOMENTUM, 2)),
		heavy_attack,
		EnemyApplyStatusAction.new(func(): return WeakenedStatus.new(2), true),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(WEAKNESS_DAMAGE)
