extends Status
class_name WeakenedStatus

# Weakened X: −X Strength while it lasts (the opposite of Momentum).
# Player: every attack card hits X fewer times. Enemy: its attack deals X less.
# The malus is read live by the holder's `strength` (see get_status_stacks),
# so cards and EnemyAttackAction need no changes.
# Suggested numbers: Weakened 1 (2 turns) on the player ≈ −3 damage a turn;
# Weakened 2–3 on the enemy ≈ −25 % of a normal attack (see BALANCE.md).

func _init(p_amount: int = 1, p_duration: int = 2) -> void:
	super._init(
		"Weakened",
		"",
		Color(0.65, 0.55, 0.85, 1.0),
		p_duration,
		p_amount
	)


func get_description() -> String:
	return "-%d Strength." % stacks
