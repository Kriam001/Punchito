extends Card
class_name PoweredKickCard

func _init():
    card_name = "Patada potenciada"
    effect_text = "Patada con bonus si la carta anterior era ARM"
    punch_bonus = 3
    card_type = Types.CardSlotType.LEG

func card_special_effect(player: Player, enemy: Enemy):
    # Determine base and extra depending on whether the card got the slot bonus
    var base_damage := 3
    var extra_on_prev_arm := 3
    if has_bonus():
        base_damage = 5
        extra_on_prev_arm = 5

    var damage := base_damage
    if previous_was_type(Types.CardSlotType.ARM):
        damage += extra_on_prev_arm

    print("Patada potenciada ejecutada. Base:", base_damage, " Total:", damage)

    # Apply damage to enemy
    if enemy:
        enemy.enemy_take_damage(damage)
