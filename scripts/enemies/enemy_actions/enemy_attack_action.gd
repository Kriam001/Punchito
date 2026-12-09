extends EnemyAction
class_name EnemyAttackAction

# damage == -1 means use enemy.enemy_attack.
var damage: int = -1


func execute(enemy: Enemy) -> void:
	var dmg: int = enemy.get_attack_damage(damage if damage >= 0 else enemy.enemy_attack)
	await enemy.enemy_generic_attack_animation(dmg)


func get_display_text(enemy: Enemy) -> String:
	var dmg: int = enemy.get_attack_damage(damage if damage >= 0 else enemy.enemy_attack)
	return "ATTACK  %d" % dmg


func get_display_color() -> Color:
	return Color(0.95, 0.35, 0.25, 1.0)
