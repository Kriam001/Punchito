extends Card
class_name EvasiveKickCard

#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()
var shield_animation = preload("res://scripts/animations/ShieldAnimation.gd").new()

func _init():
    card_name = "Evasive kick"
    effect_text = "Kicks 3 times. \nCombo (LEG): grants 3 shield."
    bonus_slot_effect = "Slot bonus: +1 extra kick and +1 extra shield."
    card_type = Types.CardSlotType.LEG
    card_subtype = Card.CardSubtype.ATTACK
    damage = 3

func card_special_effect(_player: Player, _enemy: Enemy):
    var effective_damage := damage
    var base_shield := 3
    if has_bonus():
        effective_damage += 1
        base_shield += 1

    var params: Dictionary = {
        "damage": effective_damage,
    }

    await kick_animation.play(_player, _enemy, params)

    if previous_was_type(Types.CardSlotType.LEG):
        await shield_animation.play(_player, base_shield)
