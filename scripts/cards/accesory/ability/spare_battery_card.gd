extends Card
class_name SpareBatteryCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Spare battery"
	effect_text = "Grants {shield} shield.\nChain {ACCESSORY}: +4 shield."
	bonus_slot_effect = "Slot bonus: +2 shield."
	slot_bonus_values = {"shield": 2}
	shield = 4
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))


func get_condition_extras() -> Array:
	return [extra("shield", 4, chained_after(Types.CardSlotType.ACCESORY), "Chain")]
