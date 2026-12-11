extends Card
class_name PoweredKickCard
#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
    card_name = "Powered kick"
    effect_text = "Kicks {hits} times. \nChain {ARM}: +2 kicks."
    bonus_slot_effect = "Slot bonus: +2 kicks."
    slot_bonus_values = {"hits": 2}
    damage = 2
    card_type = Types.CardSlotType.LEG
    card_subtype = Card.CardSubtype.ATTACK

func card_special_effect(_player: Player, _enemy: Enemy):
    await kick_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
    return [extra("hits", 2, chained_after(Types.CardSlotType.ARM), "Chain")]
