extends Enemy
class_name RustCrawler

# Normal enemy. Pattern: Attack → 1 Rusted scrap into the discard pile → Heavy attack → repeat.
# Rusted scrap can't be played: it only clogs the player's hand for this combat.
# Weakness: punch then kick.


func _init() -> void:
	enemy_name = "Rust Crawler"
	enemy_initial_hp = 30
	enemy_attack = 6
	enemy_defend = 5
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.LEG]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 7
	loop_pattern = [
		EnemyAttackAction.new(),
		EnemyAddCardAction.new(EnemyAddCardAction.RUSTED_SCRAP, 1),
		heavy_attack,
	]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(6)
