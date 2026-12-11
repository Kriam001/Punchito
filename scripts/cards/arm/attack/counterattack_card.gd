extends Card
class_name CounterattackCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Counterattack"
	effect_text = "Riposte: punches {hits} times.\nOtherwise, does nothing.\nBuffer."
	bonus_slot_effect = "Slot bonus: +2 damage."
	slot_bonus_values = {"hits": 2}
	damage = 6
	is_buffered = true
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	if not _player.took_damage_last_turn:
		return
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
	var p := _get_player_for_display()
	return [extra("hits", 0, p != null and p.took_damage_last_turn, "Riposte")]
