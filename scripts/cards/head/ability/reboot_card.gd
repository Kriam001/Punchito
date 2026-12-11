extends Card
class_name RebootCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Reboot"
	effect_text = "Grants {shield} shield.\nRemoves Short-circuit, unlocks a disabled slot and undoes a rewire."
	bonus_slot_effect = "Slot bonus: +2 shield."
	slot_bonus_values = {"shield": 2}
	shield = 2
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
	_player.remove_status("Short-circuit")
	var zone := _get_command_zone()
	if zone == null:
		return
	for slot in zone.get_slots_in_command_zone():
		if slot.is_disabled():
			slot.disabled_turns = 0
			slot.remove_upgrade(Types.SlotUpgrade.DISABLED)
			break
	for slot in zone.get_slots_in_command_zone():
		if slot.is_rewired():
			slot.end_rewire()
			break
