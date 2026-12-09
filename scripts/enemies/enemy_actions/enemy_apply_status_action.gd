extends EnemyAction
class_name EnemyApplyStatusAction

# Gives a status (scripts/statuses/) to the enemy itself or to the player.
#
#   var evade := EnemyApplyStatusAction.new(func(): return EvadeStatus.new(1))
#   var zap := EnemyApplyStatusAction.new(func(): return ShortCircuitStatus.new(1), true)
#
# make_status builds a fresh status each time the action runs (statuses keep
# state such as stacks, so the same instance can't be applied twice).
# Statuses count down at the end of their holder's turn, so a duration of 1
# given to the player covers exactly the player's next turn.

var make_status: Callable
# true = the status goes to the player (a debuff); false = to the enemy (a buff).
var on_player: bool = false
# true = the status only starts on its holder's next turn (see Status).
var next_turn: bool = false

const BUFF_COL := Color(0.4, 1.0, 0.4, 1.0)


func _init(p_make_status: Callable = Callable(), p_on_player: bool = false, p_next_turn: bool = false) -> void:
	make_status = p_make_status
	on_player = p_on_player
	next_turn = p_next_turn


func execute(enemy: Enemy) -> void:
	if not make_status.is_valid():
		return
	var status: Status = make_status.call()
	var host := enemy.get_parent()
	var col := get_display_color()
	AudioManager.play_sfx("enemy_debuff" if on_player else "empower", 0.0, 1.0 if on_player else 0.8)
	# Flash to telegraph the action.
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", col, AnimationConfig.t(0.12))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	await t.finished

	if on_player:
		if enemy.player == null:
			return
		# An energy orb flies from the enemy into Punchito.
		var from := CombatFX.sprite_rect(enemy.enemy_sprite).get_center()
		var to := CombatFX.sprite_rect(enemy.player.player_sprite).get_center()
		var o := CombatFX.orb(host, from, to, status.color)
		await o.arrived
		CombatFX.impact(host, to, status.color, 1.0)
		enemy.player.add_status(status, next_turn)
	else:
		enemy.add_status(status, next_turn)
		enemy.float_status_text(status.status_name.to_upper(), status.color)
	await enemy.get_tree().create_timer(AnimationConfig.t(0.4)).timeout


func get_display_text(_enemy: Enemy) -> String:
	if not make_status.is_valid():
		return "STATUS"
	var status: Status = make_status.call()
	var text := status.status_name.to_upper()
	if status.stacks > 1 or (status.stacks == 1 and not status is EvadeStatus):
		text += " %d" % status.stacks
	return text


func get_display_color() -> Color:
	return CombatFX.DEBUFF_COL if on_player else BUFF_COL
