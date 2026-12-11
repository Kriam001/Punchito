extends Card
class_name IronGuardCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Iron guard"
	effect_text = "Grants {shield} shield.\nBuffer."
	bonus_slot_effect = "Slot bonus: +2 shield."
	slot_bonus_values = {"shield": 2}
	shield = 6
	is_buffered = true
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
