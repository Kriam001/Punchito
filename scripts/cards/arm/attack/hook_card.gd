extends Card
class_name HookCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Hook"
	effect_text = "Punches {hits} times."
	bonus_slot_effect = "Slot bonus: +2 punches."
	slot_bonus_values = {"hits": 2}
	damage = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})
