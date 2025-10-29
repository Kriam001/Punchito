extends Card
class_name BasicDefendCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Escudo protector"
	effect_text = "Genera un escudo"
	shield_bonus = 5
	card_type = Types.CardSlotType.ARM
	
func card_special_effect(player: Player, enemy: Enemy):
	if has_bonus():
		shield_bonus += 2
		print("WOMBO COMBO")
	print("Habilidad especial de defensa del jugador ", player.name)
	print("Es de tipo: ", card_type)
	print("Hace un escudo de: ", shield_bonus)

	await shield_animation.play(player, shield_bonus)
