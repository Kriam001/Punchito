extends Card
class_name EvasiveKickCard

#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()
var shield_animation = preload("res://scripts/animations/ShieldAnimation.gd").new()

func _init():
    card_name = "Evasive kick"
    effect_text = "Kicks {hits} times.\nChain {LEG}: grants {shield} shield."
    bonus_slot_effect = "Slot bonus: +2 extra kick and +2 extra shield."
    shield = 4
    slot_bonus_values = {"hits": 2, "shield": 2}
    card_type = Types.CardSlotType.LEG
    card_subtype = Card.CardSubtype.ATTACK
    rarity = Card.Rarity.UNCOMMON
    damage = 4

func card_special_effect(_player: Player, _enemy: Enemy):
    await kick_animation.play(_player, _enemy, {"damage": get_value("hits")})
    if chained_after(Types.CardSlotType.LEG):
        await shield_animation.play(_player, get_value("shield"))


func get_condition_extras() -> Array:
    return [extra("shield", 0, chained_after(Types.CardSlotType.LEG), "Chain")]
