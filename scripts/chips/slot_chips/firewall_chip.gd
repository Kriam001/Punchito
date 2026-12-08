extends SlotChip
class_name FirewallChip

func _init() -> void:
	chip_name = "Firewall Chip"
	description = "Enemy debuffs (Disabled, Burn) aimed at this slot are blocked."
	color = Color(0.95, 0.28, 0.42, 1.0)  # Hot red
	blocks_debuffs = true


func block_debuff(slot: Slot) -> void:
	var host: Node = slot.get_parent().get_parent()
	var at: Vector2 = slot.slot_root.global_position
	AudioManager.play_sfx("enemy_defend", 0.0, 1.25)
	CombatFX.impact(host, at, color, 0.9)
	CombatFX.float_text(host, at + Vector2(0, -70), "BLOCKED", color, 22)
	await slot.pulse_chip_port()
