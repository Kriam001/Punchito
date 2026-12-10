extends Card
class_name PistonPunchCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Piston punch"
	effect_text = "Punches {hits} times.\nNode: +3 punches."
	bonus_slot_effect = "Slot bonus: +2 punches."
	damage = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	if has_bonus():
		hits += 2
	if is_node:
		hits += 3
	await punch_animation.play(_player, _enemy, {"damage": hits})
