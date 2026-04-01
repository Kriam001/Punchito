extends Card
class_name HeadShieldCard

var shield_animation = preload("res://scripts/animations/ShieldAnimation.gd").new()

func _init():
    card_name = "Head protection"
    effect_text = "Grants 3 shield. \nPurge. \n Combo (HEAD): This is a test."
    bonus_slot_effect = "Slot bonus: empowers the slot."
    card_type = Types.CardSlotType.HEAD
    card_subtype = Card.CardSubtype.ABILITY
    purge = true

func card_special_effect(_player: Player, _enemy: Enemy):
    var shield_amount := 3

    # If the card matched the slot, add the 'POWERED' upgrade to the slot
    if has_bonus() and current_slot:
        print("HeadShieldCard: Slot matched, adding SlotUpgrade.POWERED upgrade.")
        await current_slot.add_upgrade(Types.SlotUpgrade.POWERED)

    # Play shield animation which also applies the shield to the player
    await shield_animation.play(_player, shield_amount)
