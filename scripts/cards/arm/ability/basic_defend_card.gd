extends Card
class_name BasicDefendCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Protecting shield"
	effect_text = "Grants {shield} shield."
	bonus_slot_effect = "Slot bonus: +2 extra shield."
	slot_bonus_values = {"shield": 2}
	shield = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	
func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
