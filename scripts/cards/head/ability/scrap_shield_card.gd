extends Card
class_name ScrapShieldCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Scrap shield"
	effect_text = "Grants 5 shield."
	bonus_slot_effect = "Slot bonus: +3 extra shield."
	shield = 5
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY

func card_special_effect(_player: Player, _enemy: Enemy):
	# Calculate effective shield for this execution without mutating the base value
	var effective_shield: int = shield
	if has_bonus():
		effective_shield += 3
		print("WOMBO COMBO - Escudo de chatarra mejorado!")
	print("Escudo de chatarra activado. Protección: ", effective_shield)

	await shield_animation.play(_player, effective_shield)
