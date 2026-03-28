extends Card
class_name BasicPunchAttackCard

var punch_animation: PunchAnimation = PunchAnimation.new()

func _init():
	card_name = "Strong punch"
	effect_text = "Deals 6 damage. \nSlot bonus: +2 extra damage. \nFinisher: +5 extra damage."
	damage = 6
	card_type = Types.CardSlotType.ARM

func card_special_effect(_player: Player, _enemy: Enemy):
	# Calculate effective punch for this execution without mutating the base value
	var effective_punch: int = self.damage
	if has_bonus():
		effective_punch += 2
		print("WOMBO COMBO")
	if is_finisher:
		effective_punch += 5
	print("Habilidad especial de puñetazo del jugador ", _player.name, " al enemigo ", _enemy.name)
	print("Es de tipo: ", card_type)
	print("Hace un daño de: ", effective_punch)

	var final_damage: int = effective_punch

	var params: Dictionary = {
		"damage": final_damage,
		"attack_distance": 100.0,
		"attack_speed": 0.12,
		"impact_speed": 0.06,
		"shake_strength": 10.0,
		"tilt_angle": 8.0
	}

	await punch_animation.play(_player, _enemy, params)
