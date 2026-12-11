extends Status
class_name ExposedStatus

# Exposed: the holder has its guard down. Attacks against it deal 50 % more,
# rounded up (5 → 8, 4 → 6), for `duration` turns of the holder.
# Player or enemy.
#   Enemy: each execution of a player's attack card lands that many more hits
#     (Card.get_value → player.modify_attack_damage, which asks the enemy's
#     statuses), counting the slot bonus and every other flat extra.
#   Player: each enemy attack deals more (Enemy.get_attack_damage, also shown in
#     the intention).
# Not for status damage (Thorns, burn). It has no X: applying it again only keeps
# the longest duration. Breaking the enemy's weakness combo gives it for 2 turns
# (the rest of the player's turn and the next one).

const DAMAGE_FACTOR := 1.5
const EXPOSED_COL := Color(1.0, 0.45, 0.3, 1.0)


func _init(p_duration: int = 2) -> void:
	super._init("Exposed", "", EXPOSED_COL, p_duration, 0)


func get_description() -> String:
	return "Takes 50% more damage from attacks."


func on_applied(holder: Node) -> void:
	holder.float_status_text("EXPOSED", EXPOSED_COL)


func modify_incoming_attack_damage(_holder: Node, amount: int) -> int:
	return ceili(amount * DAMAGE_FACTOR)
