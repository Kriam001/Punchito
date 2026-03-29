extends Card
class_name PoweredKickCard
#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
    card_name = "Powered kick"
    effect_text = "Kicks 2 times. \nCombo (ARM): +2 extra kicks."
    #Slot bonus: +1 extra damage."
    damage = 2
    card_type = Types.CardSlotType.LEG

func card_special_effect(_player: Player, _enemy: Enemy):
    # Determine base and extra depending on whether the card got the slot bonus
    var base_damage := 2
    var extra_on_prev_arm := 2
    #if has_bonus():
        #base_damage = 3
        #extra_on_prev_arm = 3

    var final_damage := base_damage
    if previous_was_type(Types.CardSlotType.ARM):
        final_damage += extra_on_prev_arm

    print("Patada potenciada ejecutada. Base:", base_damage, " Total:", final_damage)
    # Prepare parameters for the animation and execute it (the animation applies the damage)
    var params: Dictionary = {
        "damage": final_damage,
        "attack_distance": 120.0,
        "attack_speed": 0.12,
        "hit_duration": 0.2,
        "jump_height": 20.0,
        "tilt_angle": 0.3
    }

    await kick_animation.play(_player, _enemy, params)
