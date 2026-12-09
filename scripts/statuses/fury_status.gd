extends Status
class_name FuryStatus

# Fury X: at the start of each of the holder's turns it gains X permanent Strength
# (for the rest of the combat), so it keeps adding up turn after turn.
# Lasts the whole combat. Works on the player and on the enemy (gain_strength).

func _init(p_amount: int = 1, p_duration: int = -1) -> void:
	super._init(
		"Fury",
		"",
		Color(1.0, 0.3, 0.2, 1.0),
		p_duration,
		p_amount
	)


func get_description() -> String:
	return "Gain %d Strength at the start of each turn." % stacks


func on_turn_start(holder: Node) -> void:
	holder.gain_strength(stacks)
