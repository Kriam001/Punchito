extends Enemy
class_name Overseer

# Champion. Pattern: Attack → Weakened on the player for 2 turns (25 % less damage) → CHARGED beam 24
# → Momentum 3 + Evade → Attack (12 + 3) → repeat.
# Weakness: headbutt then punch.

const BEAM_DAMAGE: int = 24
const MOMENTUM: int = 3
const WEAKNESS_DAMAGE: int = 12


func _init() -> void:
	enemy_name = "Overseer"
	enemy_initial_hp = 85
	enemy_attack = 12
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.HEAD, Types.CardSlotType.ARM]
	var beam := EnemyAttackAction.new()
	beam.damage = BEAM_DAMAGE
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyApplyStatusAction.new(func(): return WeakenedStatus.new(2), true),
		EnemyChargedAction.new(beam),
		EnemyMultiAction.new([
			# Momentum for 2 of its turns: this one and the next attack.
			EnemyApplyStatusAction.new(func(): return MomentumStatus.new(MOMENTUM, 2)),
			EnemyApplyStatusAction.new(func(): return EvadeStatus.new(1)),
		]),
		EnemyAttackAction.new(),
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(WEAKNESS_DAMAGE)
