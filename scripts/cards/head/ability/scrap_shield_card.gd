extends Card
class_name ScrapShieldCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Scrap shield"
	effect_text = "Grants {shield} shield."
	bonus_slot_effect = "Slot bonus: +3 extra shield."
	slot_bonus_values = {"shield": 3}
	shield = 5
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
