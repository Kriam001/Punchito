extends Status
class_name WeakenedStatus

# Weakened: the holder's attacks deal 25 % less, rounded down, for `duration` turns
# (whatever the attack hits for: 10 → 7, 4 → 3).
# Player: each execution of an attack card lands that many fewer hits
# (Card.get_value asks player.modify_attack_damage, so the card text shows it). Enemy: each attack deals less
# (Enemy.get_attack_damage, also shown in the intention).
# It has no X: applying it again only keeps the longest duration.
#   WeakenedStatus.new(2)  → 2 turns of the holder.
# (Old calls WeakenedStatus.new(x, turns) still work: the x is ignored.)

const DAMAGE_FACTOR := 0.75

func _init(p_duration: int = 2, p_legacy_duration: int = -1) -> void:
	super._init(
		"Weakened",
		"",
		Color(0.65, 0.55, 0.85, 1.0),
		p_legacy_duration if p_legacy_duration >= 0 else p_duration,
		0
	)


func get_description() -> String:
	return "Attacks deal 25% less."


func modify_attack_damage(_holder: Node, amount: int) -> int:
	return floori(amount * DAMAGE_FACTOR)
