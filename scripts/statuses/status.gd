extends RefCounted
class_name Status

# Base class for every status (buff or debuff), on the player or on the enemy.
#
# The "holder" is the fighter that carries the status: a Player or an Enemy.
# Both expose the same status API (add_status, remove_status, has_status,
# get_status, get_status_stacks, gain_shield, take_status_damage), so one status
# script works on both sides. `targets` says who may carry it.
#
# duration: turns left. -1 = until removed (permanent, or until consumed).
#   Statuses count down at the END of their holder's own turn.
#   To start a status on the holder's NEXT turn, use add_status(status, true).
# stacks: the X of the status (Thorns 2, Plating 3…). 0 = no number shown.
#   Applying a status the holder already has adds the stacks and keeps the
#   longest duration.

enum Target { PLAYER = 1, ENEMY = 2, BOTH = 3 }

var status_name: String = "Status"
var description: String = ""
var color: Color = Color(1, 1, 1, 1)
var duration: int = 1
var stacks: int = 0
var targets: int = Target.BOTH


func _init(p_name: String, p_desc: String, p_color: Color, p_duration: int = 1, p_stacks: int = 0) -> void:
	status_name = p_name
	description = p_desc
	color = p_color
	duration = p_duration
	stacks = p_stacks


func can_apply_to(holder: Node) -> bool:
	if holder is Player:
		return targets & Target.PLAYER != 0
	if holder is Enemy:
		return targets & Target.ENEMY != 0
	return false


# Called at the end of the holder's turn. Returns true if the status expired.
func tick() -> bool:
	if duration < 0:
		return false
	duration -= 1
	return duration <= 0


# Joins a second application of the same status into this one.
func merge(other: Status) -> void:
	stacks += other.stacks
	if duration < 0 or other.duration < 0:
		duration = -1
	else:
		duration = max(duration, other.duration)


func get_title() -> String:
	var t := status_name
	if stacks > 0:
		t += " %d" % stacks
	if duration >= 0:
		t += " (%d)" % duration
	return t


# Text shown in the status box. Override to include the stacks.
func get_description() -> String:
	return description


# ── Hooks (override in subclasses) ──────────────────────────────────────────

func on_applied(_holder: Node) -> void:
	pass


func on_removed(_holder: Node) -> void:
	pass


# Start of the holder's turn, after its shield reset.
func on_turn_start(_holder: Node) -> void:
	pass


# End of the holder's turn, before the countdown.
func on_turn_end(_holder: Node) -> void:
	pass


# Return true to keep the holder's shield when its turn starts.
func keeps_shield(_holder: Node) -> bool:
	return false


# An attack is about to hit the holder. Return true to cancel it entirely.
# (For the enemy, "an attack" is one execution of a player's attack card.)
func try_evade(_holder: Node, _attacker: Node) -> bool:
	return false


# The holder attacks for `amount`: return the damage it really deals (Weakened…).
# Player: amount = the hits of one execution of an attack card. Enemy: one attack.
func modify_attack_damage(_holder: Node, amount: int) -> int:
	return amount


# The holder is attacked for `amount`: return the damage it really takes (Exposed…).
# Runs after the attacker's modify_attack_damage.
func modify_incoming_attack_damage(_holder: Node, amount: int) -> int:
	return amount


# An attack hit the holder (it was not evaded; the shield may have blocked it).
func on_attacked(_holder: Node, _attacker: Node) -> void:
	pass
