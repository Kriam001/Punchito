extends Card
class_name SidestepCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Sidestep"
	effect_text = "Grants 2 shield.\nMomentum 1."
	bonus_slot_effect = "Slot bonus: +2 shield."
	shield = 2
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield + (2 if has_bonus() else 0)
	await shield_animation.play(_player, amount)
	_player.add_status(MomentumStatus.new(1))
