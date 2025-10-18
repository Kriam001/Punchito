extends Card
class_name DefenseCard

func _init():
	card_name = "Defensa"
	effect_text = "Da 5 de escudo"
	shield_bonus = 5

func special_effect():
	print("Habilidad especial de defensa!")
