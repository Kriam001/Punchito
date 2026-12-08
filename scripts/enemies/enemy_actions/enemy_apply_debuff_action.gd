extends EnemyAction
class_name EnemyApplyDebuffAction

# Which SlotUpgrade debuff to apply. Defaults to DISABLED.
var debuff_type: int = Types.SlotUpgrade.DISABLED
# For DISABLED: number of player turns the slot stays locked (0 = whole combat).
var turns: int = 0
# For BURNED: number of burn stacks to add.
var burn_amount: int = 1

const BURN_COL := Color(1.0, 0.5, 0.12, 1.0)


func execute(enemy: Enemy) -> void:
	var command_zone = enemy.get_parent().get_node_or_null("CommandZone")
	if not command_zone:
		return
	var slots: Array = command_zone.get_slots_in_command_zone()
	if slots.is_empty():
		return

	AudioManager.play_sfx("enemy_debuff")
	# Purple (or orange, for burn) flash to telegraph the debuff.
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", get_display_color(), AnimationConfig.t(0.12))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	await t.finished

	var target_slot: Slot = slots[randi() % slots.size()]
	# A cursed energy orb flies from the enemy into the slot.
	var host := enemy.get_parent()
	var from := CombatFX.sprite_rect(enemy.enemy_sprite).get_center()
	var to := target_slot.slot_root.global_position
	var fx_col: Color = BURN_COL if debuff_type == Types.SlotUpgrade.BURNED else CombatFX.DEBUFF_COL
	var o := CombatFX.orb(host, from, to, fx_col)
	await o.arrived
	# A Firewall chip in the slot stops the debuff.
	if target_slot.equipped_chip and target_slot.equipped_chip.blocks_debuffs:
		await target_slot.equipped_chip.block_debuff(target_slot)
		return
	CombatFX.impact(host, to, fx_col, 1.2)
	match debuff_type:
		Types.SlotUpgrade.DISABLED:
			await target_slot.apply_disabled(turns)
		Types.SlotUpgrade.BURNED:
			await target_slot.apply_burn(burn_amount)


func get_display_text(_enemy: Enemy) -> String:
	if debuff_type == Types.SlotUpgrade.BURNED:
		return "BURN  %d" % burn_amount
	if debuff_type == Types.SlotUpgrade.DISABLED and turns > 0:
		return "LOCK  %d" % turns
	return "DEBUFF"


func get_display_color() -> Color:
	if debuff_type == Types.SlotUpgrade.BURNED:
		return BURN_COL
	return Color(0.8, 0.4, 1.0, 1.0)
