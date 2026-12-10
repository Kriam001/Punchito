extends Card
class_name HaymakerCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Haymaker"
	effect_text = "Punches {hits} times.\nFinisher: punches {hits:11} times instead."
	bonus_slot_effect = "Slot bonus: +2 punches."
	damage = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = (11 if is_finisher else damage) + get_strength_bonus(_player)
	if has_bonus():
		hits += 2
	await punch_animation.play(_player, _enemy, {"damage": hits})
