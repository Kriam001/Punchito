extends Card
class_name HeadShieldCard

var shield_animation = preload("res://scripts/animations/ShieldAnimation.gd").new()

func _init():
    card_name = "Head protection"
    effect_text = "Grants {shield} shield. \nPurge."
    bonus_slot_effect = "Slot bonus: empowers the slot."
    shield = 3
    card_type = Types.CardSlotType.HEAD
    card_subtype = Card.CardSubtype.ABILITY
    purge = true

func card_special_effect(_player: Player, _enemy: Enemy):
    # If the card matched the slot, add the 'POWERED' upgrade to the slot
    if has_bonus() and current_slot:
        await current_slot.add_upgrade(Types.SlotUpgrade.POWERED)
    await shield_animation.play(_player, get_value("shield"))
