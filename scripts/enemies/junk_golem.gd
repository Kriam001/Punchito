extends Enemy
class_name JunkGolem

# Veteran. Pattern: Attack → 2 Rusted scrap into the discard pile → Heavy attack
# → Defend 10 + Fortified (keeps that shield through its next turn) → Heal 6 → repeat.
# Rusted scrap can't be played: it only clogs the player's hand.
# Weakness: kick then headbutt.

const WEAKNESS_DAMAGE: int = 10


func _init() -> void:
	enemy_name = "Junk Golem"
	enemy_initial_hp = 58
	enemy_attack = 11
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.LEG, Types.CardSlotType.HEAD]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 12
	var heal := EnemyApplyBuffAction.new()
	heal.amount = 6
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyAddCardAction.new(EnemyAddCardAction.RUSTED_SCRAP, 2),
		heavy_attack,
		EnemyMultiAction.new([
			EnemyDefendAction.new(),
			EnemyApplyStatusAction.new(func(): return FortifiedStatus.new()),
		]),
		heal,
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(WEAKNESS_DAMAGE)
