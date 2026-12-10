extends Card
class_name OneTwoCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "One-two"
	effect_text = "Punches {hits} times.\nChain (ARM): +3 punches."
	bonus_slot_effect = "Slot bonus: +1 punch."
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	if has_bonus():
		hits += 1
	if previous_was_type(Types.CardSlotType.ARM):
		hits += 3
	await punch_animation.play(_player, _enemy, {"damage": hits})
