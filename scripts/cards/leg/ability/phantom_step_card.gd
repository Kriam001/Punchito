extends Card
class_name PhantomStepCard

func _init():
	card_name = "Phantom step"
	effect_text = "Evade.\nSplit-second.\nPurge."
	bonus_slot_effect = ""
	is_split_second = true
	purge = true
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.MYTHIC

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(EvadeStatus.new())
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
