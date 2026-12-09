extends Status
class_name MomentumStatus

# Momentum X: +X Strength until the end of the holder's turn.
# Player: every attack card hits X more times. Enemy: its attack deals X more.
# The bonus is read live by the holder's `strength` (see get_status_stacks).
# An enemy acts once per turn, so it buffs itself with add_status(status, true).

func _init(p_amount: int = 1, p_duration: int = 1) -> void:
	super._init(
		"Momentum",
		"",
		Color(1.0, 0.55, 0.2, 1.0),
		p_duration,
		p_amount
	)


func get_title() -> String:
	# "This turn" is already in the text; a "(1)" next to the X only confuses.
	if duration == 1:
		return "%s %d" % [status_name, stacks]
	return super.get_title()


func get_description() -> String:
	return "+%d Strength this turn." % stacks
