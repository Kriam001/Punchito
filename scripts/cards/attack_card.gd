extends Card
class_name AttackCard

func _init():
	card_name = "Ataque"
	effect_text = "Da 3 golpes"
	punch_bonus = 3

func special_effect():
	print("Habilidad especial de ataque!")
