extends Status
class_name PlatingStatus

# Plating X: the holder gains X shield at the start of each of its turns.

func _init(p_amount: int = 1, p_duration: int = -1) -> void:
	super._init(
		"Plating",
		"",
		Color(0.78, 0.82, 0.92, 1.0),
		p_duration,
		p_amount
	)


func get_description() -> String:
	return "Gain %d shield at the start of each turn." % stacks


func on_turn_start(holder: Node) -> void:
	holder.gain_shield(stacks)
