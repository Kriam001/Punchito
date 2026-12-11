extends Card
class_name SteelWallCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Steel wall"
	effect_text = "Grants {shield} shield.\nFortified."
	bonus_slot_effect = "Slot bonus: +3 shield."
	slot_bonus_values = {"shield": 3}
	shield = 8
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
	_player.add_status(FortifiedStatus.new())
