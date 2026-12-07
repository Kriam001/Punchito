extends EnemyAction
class_name EnemyApplyBuffAction

enum BuffType { HEAL }

var buff_type: int = BuffType.HEAL
# Amount used by the buff (HP restored for HEAL, etc.)
var amount: int = 10


func execute(enemy: Enemy) -> void:
	AudioManager.play_sfx("empower", 0.0, 0.8)
	# Green flash to telegraph the buff.
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", Color(0.4, 1.0, 0.4, 1.0), AnimationConfig.t(0.12))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	await t.finished

	match buff_type:
		BuffType.HEAL:
			CombatFX.heal_fx(enemy.get_parent(), enemy.enemy_sprite, amount)
			enemy.enemy_heal(amount)
			await enemy.get_tree().create_timer(AnimationConfig.t(0.5)).timeout


func get_display_text(_enemy: Enemy) -> String:
	match buff_type:
		BuffType.HEAL:
			return "BUFF  +%d HP" % amount
		_:
			return "BUFF"


func get_display_color() -> Color:
	return Color(0.4, 1.0, 0.4, 1.0)
