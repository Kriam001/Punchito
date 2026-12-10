extends Card
class_name HookCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Hook"
	effect_text = "Punches {hits} times."
	bonus_slot_effect = "Slot bonus: +2 punches."
	damage = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	if has_bonus():
		hits += 2
	await punch_animation.play(_player, _enemy, {"damage": hits})
