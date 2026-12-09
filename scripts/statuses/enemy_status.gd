extends Status
class_name EnemyStatus

# A status that only an enemy can carry.
# Statuses both sides can carry extend Status directly (see status.gd).


func _init(p_name: String, p_desc: String, p_color: Color, p_duration: int = 1, p_stacks: int = 0) -> void:
	super._init(p_name, p_desc, p_color, p_duration, p_stacks)
	targets = Target.ENEMY
