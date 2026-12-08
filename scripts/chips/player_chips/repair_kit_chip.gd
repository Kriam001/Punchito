extends Chip
class_name RepairKitChip

const HEAL_AMOUNT: int = 6

func _init() -> void:
	chip_name = "Repair Kit"
	rarity = Card.Rarity.UNCOMMON
	description = "Heal %d HP after winning a combat." % HEAL_AMOUNT
	color = Color(0.55, 1.0, 0.35, 1.0)  # Lime green


func on_combat_victory(player: Player) -> void:
	var healed: int = mini(HEAL_AMOUNT, player.player_initial_hp - player.player_current_hp)
	if healed <= 0:
		return
	player.player_current_hp += healed
	player.update_player_hp_display()
	AudioManager.play_sfx("empower", 0.0, 1.1)
	CombatFX.heal_fx(player.get_parent(), player.player_sprite, healed)
	await player.get_tree().create_timer(AnimationConfig.t(0.9)).timeout
