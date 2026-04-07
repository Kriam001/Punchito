extends Card
class_name BasicDefendCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Protecting shield"
	effect_text = "Grants 3 shield. \nOpener: +3 extra shield."
	bonus_slot_effect = "Slot bonus: +2 extra shield."
	shield = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	
func card_special_effect(_player: Player, _enemy: Enemy):
	# Calculate effective shield for this execution without mutating the base value
	var effective_shield: int = shield
	if has_bonus():
		effective_shield += 2
		print("WOMBO COMBO")
	if is_opener:
		effective_shield += 3
	print("Habilidad especial de defensa del jugador ", _player.name)
	print("Es de tipo: ", card_type)
	print("Hace un escudo de: ", effective_shield)

	await shield_animation.play(_player, effective_shield)
