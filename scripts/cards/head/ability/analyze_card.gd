extends Card
class_name AnalyzeCard

func _init():
	card_name = "Analyze"
	effect_text = "Empowers the next card in the sequence."
	bonus_slot_effect = "Slot bonus: also empowers this slot."
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	empower_next_card()
	if has_bonus() and current_slot:
		await current_slot.add_upgrade(Types.SlotUpgrade.POWERED)
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
