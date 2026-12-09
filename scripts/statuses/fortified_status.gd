extends Status
class_name FortifiedStatus

# Fortified: the holder's shield is not reset at the start of its next turn.
# Then it is used up.

func _init() -> void:
	super._init(
		"Fortified",
		"Shield is kept at the start of the next turn.",
		Color(0.35, 0.55, 1.0, 1.0),
		-1
	)


func keeps_shield(_holder: Node) -> bool:
	return true


func on_turn_start(holder: Node) -> void:
	holder.remove_status(status_name)
