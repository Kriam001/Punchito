extends Card
class_name ScrapShieldCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Escudo de chatarra"
	effect_text = "Pone un escudo protector"
	shield_bonus = 10
	card_type = Types.CardSlotType.HEAD

func card_special_effect(_player: Player, _enemy: Enemy):
	# Calculate effective shield for this execution without mutating the base value
	var effective_shield: int = shield_bonus
	if has_bonus():
		effective_shield += 5
		print("WOMBO COMBO - Escudo de chatarra mejorado!")
	print("Escudo de chatarra activado. Protección: ", effective_shield)

	await shield_animation.play(_player, effective_shield)
