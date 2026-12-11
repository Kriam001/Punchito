extends Card
class_name SpringboardCard

func _init():
	card_name = "Springboard"
	effect_text = "Momentum {momentum}.\nOpener: Momentum {momentum:3} instead."
	bonus_slot_effect = "Slot bonus: +1 Momentum."
	base_values = {"momentum": 1}
	slot_bonus_values = {"momentum": 1}
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(MomentumStatus.new(get_value("momentum")))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout


func get_base(stat: String) -> int:
	if stat == "momentum" and in_opener():
		return 3
	return super(stat)


func get_condition_extras() -> Array:
	return [extra("momentum", 0, in_opener(), "Opener")]
