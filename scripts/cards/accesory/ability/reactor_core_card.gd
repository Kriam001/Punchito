extends Card
class_name ReactorCoreCard

func _init():
	card_name = "Reactor core"
	effect_text = "Fury 1 for the rest of the combat.\nPurge."
	bonus_slot_effect = ""
	purge = true
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.MYTHIC

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(FuryStatus.new(1))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
