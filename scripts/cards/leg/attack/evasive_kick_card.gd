extends Card
class_name EvasiveKickCard

#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()
var shield_animation = preload("res://scripts/animations/ShieldAnimation.gd").new()

func _init():
    card_name = "Evasive kick"
    effect_text = "Kicks {hits} times. \nChain {LEG}: grants 4 shield."
    bonus_slot_effect = "Slot bonus: +2 extra kick and +2 extra shield."
    card_type = Types.CardSlotType.LEG
    card_subtype = Card.CardSubtype.ATTACK
    rarity = Card.Rarity.UNCOMMON
    damage = 4

func card_special_effect(_player: Player, _enemy: Enemy):
    var effective_damage: int = damage + get_strength_bonus(_player)
    var base_shield := 4
    if has_bonus():
        effective_damage += 2
        base_shield += 2

    var params: Dictionary = {
        "damage": effective_damage,
    }

    await kick_animation.play(_player, _enemy, params)

    if previous_was_type(Types.CardSlotType.LEG):
        await shield_animation.play(_player, base_shield)
