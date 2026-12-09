extends Status
class_name PlayerStatus

# A status that only the player can carry (Strength's display, Short-circuit…).
# Statuses both sides can carry extend Status directly (see status.gd).


func _init(p_name: String, p_desc: String, p_color: Color, p_duration: int = 1, p_stacks: int = 0) -> void:
	super._init(p_name, p_desc, p_color, p_duration, p_stacks)
	targets = Target.PLAYER
