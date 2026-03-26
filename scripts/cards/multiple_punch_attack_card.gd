extends Card
class_name MultiplePunchAttackCard

var punch_animation: PunchAnimation = PunchAnimation.new()

func _init():
	card_name = "Multiple punch"
	effect_text = "Deals 3 damage twice. 
	Slot bonus: +1 extra damage on each punch."
	damage = 3
	card_type = Types.CardSlotType.ARM

func card_special_effect(_player: Player, _enemy: Enemy):
	# Calculate effective punch for this execution without mutating the base value
	var effective_punch: int = self.damage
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
		"punch_number": punch_number,
		"attack_distance": 100.0,
		"attack_speed": 0.12,
		"impact_speed": 0.06,
		"shake_strength": 10.0,
		"tilt_angle": 8.0
	}

	await punch_animation.play(_player, _enemy, params)
