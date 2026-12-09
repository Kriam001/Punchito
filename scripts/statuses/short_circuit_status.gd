extends PlayerStatus
class_name ShortCircuitStatus

# Short-circuit: prevents the player from playing cards on their matching slot type.
# (ARM cards can't go to ARM slots, LEG cards can't go to LEG slots, etc.)
# Player only. Counts down at the end of the player's turn, so a card that
# short-circuits you "next turn" applies it with player.add_status(status, true).

func _init(p_duration: int = 1) -> void:
	super._init(
		"Short-circuit",
		"Cannot play cards on their matching slot type.",
		Color(0.3, 0.8, 1.0, 1.0),
		p_duration
	)
