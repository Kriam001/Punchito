extends Card
class_name BasicDefendCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Escudo protector"
	effect_text = "Genera un escudo"
	shield_bonus = 5
	card_type = Types.CardSlotType.ARM
	
func card_special_effect(player: Player, enemy: Enemy):
	# Calculate effective shield for this execution without mutating the base value
	var effective_shield: int = shield_bonus
	if has_bonus():
		effective_shield += 2
		print("WOMBO COMBO")
	print("Habilidad especial de defensa del jugador ", player.name)
	print("Es de tipo: ", card_type)
	print("Hace un escudo de: ", effective_shield)

	await shield_animation.play(player, effective_shield)
