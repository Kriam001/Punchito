extends Card
class_name MastermindCard

func _init():
	card_name = "Mastermind"
	effect_text = "Opener: every other card in the sequence is empowered.\nPurge."
	bonus_slot_effect = ""
	purge = true
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.MYTHIC

func card_special_effect(_player: Player, _enemy: Enemy):
	if in_opener():
		for c in get_sequence_cards():
			if c != self:
				c.temp_empowered = true
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout


func get_condition_extras() -> Array:
	return [extra("empower", 0, in_opener(), "Opener")]
