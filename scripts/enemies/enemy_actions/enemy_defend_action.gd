extends EnemyAction
class_name EnemyDefendAction

# shield_amount == -1 means use enemy.enemy_defend.
var shield_amount: int = -1


func execute(enemy: Enemy) -> void:
	var amount := shield_amount if shield_amount >= 0 else enemy.enemy_defend
	AudioManager.play_sfx("enemy_defend")
	enemy.enemy_shield += amount
	enemy._update_shield_display()
	CombatFX.shield_fx(enemy.get_parent(), enemy.enemy_sprite, amount, Color(0.35, 0.75, 1.0))
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", Color(0.4, 0.75, 1.0, 1.0), AnimationConfig.t(0.12))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	t.tween_interval(AnimationConfig.t(0.4))
	await t.finished


func get_display_text(enemy: Enemy) -> String:
	var amount := shield_amount if shield_amount >= 0 else enemy.enemy_defend
	return "DEFEND  %d" % amount


func get_display_color() -> Color:
	return Color(0.35, 0.75, 1.0, 1.0)
