extends RefCounted
class_name PlayerStatus

# Base class for all player statuses.
# duration: turns remaining. -1 means permanent (never expires).

var status_name: String = "Status"
var description: String = ""
var color: Color = Color(1, 1, 1, 1)
var duration: int = 1  # turns remaining


func _init(p_name: String, p_desc: String, p_color: Color, p_duration: int = 1) -> void:
	status_name = p_name
	description = p_desc
	color = p_color
	duration = p_duration


# Called at the start of a new player turn. Returns true if the status expired.
func tick() -> bool:
	if duration < 0:
		return false  # permanent
	duration -= 1
	return duration <= 0


# Override in subclasses to define special behavior.
func on_applied(player: Node) -> void:
	pass


func on_removed(player: Node) -> void:
	pass
