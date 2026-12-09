extends Status
class_name EvadeStatus

# Evade: the next attack against the holder deals 0. Each stack dodges one attack.
# Player: one enemy attack. Enemy: one execution of a player's attack card
# (all its hits miss and it doesn't advance the weakness combo).

func _init(p_charges: int = 1) -> void:
	super._init(
		"Evade",
		"",
		Color(0.75, 0.95, 1.0, 1.0),
		-1,
		p_charges
	)


func get_title() -> String:
	return status_name if stacks <= 1 else "%s %d" % [status_name, stacks]


func get_description() -> String:
	if stacks <= 1:
		return "The next attack deals 0."
	return "The next %d attacks deal 0." % stacks


func try_evade(holder: Node, _attacker: Node) -> bool:
	stacks -= 1
	holder.float_status_text("EVADE", color)
	if stacks <= 0:
		holder.remove_status(status_name)
	else:
		holder.refresh_statuses()
	return true
