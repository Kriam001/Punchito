extends Card
class_name PoweredKickCard
var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()

func _init():
    card_name = "Patada potenciada"
    effect_text = "Patada con bonus si la carta anterior era ARM"
    punch_bonus = 2
    card_type = Types.CardSlotType.LEG

func card_special_effect(player: Player, enemy: Enemy):
    # Determine base and extra depending on whether the card got the slot bonus
    var base_damage := 2
    var extra_on_prev_arm := 2
    if has_bonus():
        base_damage = 3
        extra_on_prev_arm = 3

    var damage := base_damage
    if previous_was_type(Types.CardSlotType.ARM):
        damage += extra_on_prev_arm

    print("Patada potenciada ejecutada. Base:", base_damage, " Total:", damage)
    # Prepare parameters for the animation and execute it (the animation applies the damage)
    var params: Dictionary = {
        "damage": damage,
        "attack_distance": 120.0,
        "attack_speed": 0.12,
        "impact_speed": 0.12,
        "tilt_angle": 0.3
    }

    await kick_animation.play(player, enemy, params)
    enemy.enemy_take_damage(damage)
