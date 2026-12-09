extends Card
class_name SteelWallCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Steel wall"
	effect_text = "Grants 8 shield.\nFortified."
	bonus_slot_effect = "Slot bonus: +3 shield."
	shield = 8
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield + (3 if has_bonus() else 0)
	await shield_animation.play(_player, amount)
	_player.add_status(FortifiedStatus.new())
