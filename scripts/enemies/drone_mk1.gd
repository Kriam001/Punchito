extends Enemy
class_name DroneMk1

# Pattern: Attack → Attack → Shield → repeat

var _action_index: int = 0


func _init() -> void:
	enemy_name = "Drone Mk.I"
	enemy_initial_hp = 30
	enemy_attack = 8
	enemy_defend = 10
	weakness_combo = [Types.CardSlotType.ARM, Types.CardSlotType.ARM, Types.CardSlotType.LEG]


func on_weakness_combo_triggered() -> void:
	await enemy_take_damage(5)


func advance_intention() -> void:
	_action_index = (_action_index + 1) % 3
	match _action_index:
		0, 1:
			current_intention = Intention.ATTACK
		2:
			current_intention = Intention.DEFEND
