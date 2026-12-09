extends Status
class_name ThornsStatus

# Thorns X: whenever the holder is attacked, the attacker takes X damage
# (even if the shield blocks the attack; not if it is evaded).
# Player: once per enemy attack. Enemy: once per execution of a player's attack card.
# Thorns damage never advances combos.

func _init(p_amount: int = 1, p_duration: int = -1) -> void:
	super._init(
		"Thorns",
		"",
		Color(0.6, 0.9, 0.3, 1.0),
		p_duration,
		p_amount
	)


func get_description() -> String:
	return "Attackers take %d damage." % stacks


func on_attacked(_holder: Node, attacker: Node) -> void:
	if attacker and is_instance_valid(attacker):
		attacker.take_status_damage(stacks)
