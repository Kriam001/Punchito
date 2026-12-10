extends Card
class_name JabCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Jab"
	effect_text = "Punches {hits} times.\nOpener: +2 punches."
	bonus_slot_effect = "Slot bonus: +1 punch."
	damage = 2
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	if has_bonus():
		hits += 1
	if is_opener:
		hits += 2
	await punch_animation.play(_player, _enemy, {"damage": hits})
