extends Card
class_name BasicPunchAttackCard

#var punch_animation: PunchAnimation = PunchAnimation.new()
var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Strong punch"
	effect_text = "Punches 4 times. \nSlot bonus: +2 extra punches. \nFinisher: +5 extra punches."
	damage = 4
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
		"hit_duration": 0.2,
		"hit_distance": 12.0
	}

	await punch_animation.play(_player, _enemy, params)
