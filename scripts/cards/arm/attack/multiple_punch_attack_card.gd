extends Card
class_name MultiplePunchAttackCard

#var punch_animation: PunchAnimation = PunchAnimation.new()
var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Multiple punch"
	effect_text = "Punches {hits} times twice."
	bonus_slot_effect = "Slot bonus: +1 extra punch on each burst."
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	# Calculate effective punch for this execution without mutating the base value
	var effective_punch: int = self.damage + get_strength_bonus(_player)
	if has_bonus():
		effective_punch += 1
		print("WOMBO COMBO MULTIPLE")
	print("Habilidad especial de puñetazo del jugador ", _player.name, " al enemigo ", _enemy.name)
	print("Es de tipo: ", card_type)
	print("Hace un daño de: ", effective_punch, " dos veces")

	var final_damage: int = effective_punch
	var punch_number = 2

	var params: Dictionary = {
		"damage": final_damage,
		"burst_count": punch_number,
	}

	await punch_animation.play(_player, _enemy, params)
