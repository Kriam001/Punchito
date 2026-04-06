extends Enemy
class_name DummyBot

# Alternates between attacking and defending for 10 each turn.

var _action_index: int = 0


func _init() -> void:
	enemy_name = "Dummy Bot"
	enemy_initial_hp = 30
	enemy_attack = 10
	enemy_defend = 10


func advance_intention() -> void:
	_action_index = (_action_index + 1) % 2
	current_intention = Intention.ATTACK if _action_index == 0 else Intention.DEFEND
