extends Card
class_name EvasiveKickCard

#var kick_animation = preload("res://scripts/animations/KickAnimation.gd").new()
var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()
var shield_animation = preload("res://scripts/animations/ShieldAnimation.gd").new()

func _init():
    card_name = "Evasive kick"
    effect_text = "Kicks 3 times. \nCombo (LEG): grants 3 shield."
    #Slot bonus: +1 extra damage and +1 extra shield."
    card_type = Types.CardSlotType.LEG

func card_special_effect(_player: Player, _enemy: Enemy):
    # Base values
    var base_damage := 3
    var base_shield := 3

    # If the card matched the slot (has bonus), both damage and shield become 5
    #if has_bonus():
        #base_damage = 4
        #base_shield = 4

    var final_damage := base_damage

    # Prepare parameters for the kick animation (it will apply the damage)
    var params: Dictionary = {
        "damage": final_damage,
        "attack_distance": 120.0,
        "attack_speed": 0.12,
        "hit_duration": 0.2,
        "jump_height": 20.0,
        "tilt_angle": 0.3
    }

    # Play the kick animation which applies damage to the enemy
    await kick_animation.play(_player, _enemy, params)

    # If the previous executed card was of type LEG, grant shield to the player
    if previous_was_type(Types.CardSlotType.LEG):
        # Use ShieldAnimation which will call player.player_add_shield(amount)
        await shield_animation.play(_player, base_shield)
