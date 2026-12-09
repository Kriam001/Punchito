extends Enemy
class_name SpikyBot

# Normal enemy. Covered in spikes: it has Thorns from the start of the combat,
# so every attack card the player executes costs 1 HP (shield stops it).
# Pattern: Attack → Attack → Defend → repeat.
# Weakness: headbutt then punch.

const THORNS: int = 1


func _init() -> void:
	enemy_name = "Spiky Bot"
	enemy_initial_hp = 28
	enemy_attack = 4
	enemy_defend = 5
	weakness_combo = [Types.CardSlotType.HEAD, Types.CardSlotType.ARM]
	var heavy_attack := EnemyAttackAction.new()
	heavy_attack.damage = 5
	loop_pattern = [
		EnemyAttackAction.new(),
		heavy_attack,
		EnemyDefendAction.new(),
	]


func _ready() -> void:
	super._ready()
	add_status(ThornsStatus.new(THORNS))


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(6)
