extends Card
class_name PoweredKickCard
#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
    card_name = "Powered kick"
    effect_text = "Kicks 2 times. \nCombo (ARM): +2 extra kicks."
    bonus_slot_effect = "Slot bonus: +1 extra kick."
    damage = 2
    card_type = Types.CardSlotType.LEG
    card_subtype = Card.CardSubtype.ATTACK

func card_special_effect(_player: Player, _enemy: Enemy):
    var effective_damage := damage
    var extra_on_prev_arm := 2
    if has_bonus():
        effective_damage += 1
        extra_on_prev_arm += 1
    if previous_was_type(Types.CardSlotType.ARM):
        effective_damage += extra_on_prev_arm

    var params: Dictionary = {
        "damage": effective_damage,
    }

    await kick_animation.play(_player, _enemy, params)
