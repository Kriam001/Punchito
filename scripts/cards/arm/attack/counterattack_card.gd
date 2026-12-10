extends Card
class_name CounterattackCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Counterattack"
	effect_text = "Riposte: punches {hits} times.\nOtherwise, does nothing.\nBuffer."
	bonus_slot_effect = "Slot bonus: +2 damage."
	damage = 6
	is_buffered = true
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var actual_damage: int = damage + (2 if has_bonus() else 0) + get_strength_bonus(_player)

	if not _player.took_damage_last_turn:
		return

	var params: Dictionary = {
		"damage": actual_damage,
	}
	await punch_animation.play(_player, _enemy, params)
