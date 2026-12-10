extends Card
class_name PoweredKickCard
#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
    card_name = "Powered kick"
    effect_text = "Kicks {hits} times. \nChain (ARM): +2 kicks."
    bonus_slot_effect = "Slot bonus: +2 kicks."
    damage = 2
    card_type = Types.CardSlotType.LEG
    card_subtype = Card.CardSubtype.ATTACK

func card_special_effect(_player: Player, _enemy: Enemy):
    var effective_damage: int = damage + get_strength_bonus(_player)
    var extra_on_prev_arm := 2
    if has_bonus():
        effective_damage += 2
    if previous_was_type(Types.CardSlotType.ARM):
        effective_damage += extra_on_prev_arm

    var params: Dictionary = {
        "damage": effective_damage,
    }

    await kick_animation.play(_player, _enemy, params)
