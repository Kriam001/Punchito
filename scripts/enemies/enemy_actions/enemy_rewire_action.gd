extends EnemyAction
class_name EnemyRewireAction

# Rewires one of the player's slots (Slot.apply_rewire): for `turns` player turns
# it becomes another type, so other body parts get its slot bonus.
# Picks a random slot that can be rewired and isn't yet; if every one already is,
# it renews one of them. A Firewall chip in the slot stops it.

const REWIRE_COL := Color(0.3, 0.85, 1.0, 1.0)

var turns: int = 2


func _init(p_turns: int = 2) -> void:
	turns = p_turns


func execute(enemy: Enemy) -> void:
	var command_zone = enemy.get_parent().get_node_or_null("CommandZone")
	if not command_zone:
		return
	var candidates: Array = command_zone.get_slots_in_command_zone().filter(
		func(s): return s.can_rewire())
	if candidates.is_empty():
		return
	var fresh: Array = candidates.filter(func(s): return not s.is_rewired())
	if not fresh.is_empty():
		candidates = fresh
	var target_slot: Slot = candidates[randi() % candidates.size()]

	AudioManager.play_sfx("enemy_debuff")
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", REWIRE_COL, AnimationConfig.t(0.12))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	await t.finished

	var host := enemy.get_parent()
	var from := CombatFX.sprite_rect(enemy.enemy_sprite).get_center()
	var to := target_slot.slot_root.global_position
	var o := CombatFX.orb(host, from, to, REWIRE_COL)
	await o.arrived
	if target_slot.equipped_chip and target_slot.equipped_chip.blocks_debuffs:
		await target_slot.equipped_chip.block_debuff(target_slot)
		return
	CombatFX.impact(host, to, REWIRE_COL, 1.2)
	await target_slot.apply_rewire(turns)


func get_display_text(_enemy: Enemy) -> String:
	return "REWIRE  %d" % turns


func get_display_color() -> Color:
	return REWIRE_COL
