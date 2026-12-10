extends EnemyAction
class_name EnemyChargedAction

# A charged action wraps ANY other action (attack, defend, buff, debuff…):
#   Before it starts, the intention says "CHARGE …": next enemy turn it charges.
#   1st enemy turn: the enemy only charges. From then on the intention shows the
#     wrapped action as usual ("ATTACK 20"): that is what it will do next turn.
#     While it charges, energy gathers into it (ChargeAura, Enemy.set_charge_fx).
#   2nd enemy turn: it runs the wrapped action.
# If the player completes the enemy's weakness combo while it charges, the enemy
# is Stunned and the charge is lost: the wrapped action never runs.
# Enemy.perform_action() drives this (see "Charged actions" in enemy.gd).
#
# Usage in an enemy's pattern:
#   var big_hit := EnemyAttackAction.new()
#   big_hit.damage = 20
#   loop_pattern = [EnemyAttackAction.new(), EnemyChargedAction.new(big_hit)]

const CHARGE_COL := Color(1.0, 0.85, 0.25, 1.0)

var action: EnemyAction


func _init(p_action: EnemyAction = null) -> void:
	action = p_action


# The charging turn: a glow that telegraphs what is coming.
func charge(enemy: Enemy) -> void:
	AudioManager.play_sfx("empower", 0.0, 0.6)
	enemy.float_status_text("CHARGING", CHARGE_COL)
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", CHARGE_COL, AnimationConfig.t(0.2))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.3))
	t.tween_interval(AnimationConfig.t(0.3))
	await t.finished


# The turn after charging: the wrapped action.
func execute(enemy: Enemy) -> void:
	if action:
		await action.execute(enemy)
	else:
		await super.execute(enemy)


func get_display_text(enemy: Enemy) -> String:
	var inner := action.get_display_text(enemy) if action else "ACTION"
	if enemy.is_charging():
		return inner
	return "CHARGE  " + inner


# The charge colour, so a coming charged action stands out. While it charges,
# Enemy._update_intention_display uses the wrapped action's colour instead.
func get_display_color() -> Color:
	return CHARGE_COL
