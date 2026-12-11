extends Card
class_name HaymakerCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Haymaker"
	effect_text = "Punches {hits} times.\nFinisher: punches {hits:11} times instead."
	bonus_slot_effect = "Slot bonus: +2 punches."
	slot_bonus_values = {"hits": 2}
	damage = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_base(stat: String) -> int:
	if stat == "hits" and in_finisher():
		return 11
	return super(stat)


func get_condition_extras() -> Array:
	return [extra("hits", 0, in_finisher(), "Finisher")]
