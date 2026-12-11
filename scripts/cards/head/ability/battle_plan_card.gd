extends Card
class_name BattlePlanCard

func _init():
	card_name = "Battle plan"
	effect_text = "Draw {draw} more cards next turn.\nBuffer."
	bonus_slot_effect = "Slot bonus: +1 card."
	base_values = {"draw": 2}
	slot_bonus_values = {"draw": 1}
	is_buffered = true
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_draw_next_turn(get_value("draw"))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
