extends EnemyAction
class_name EnemyMultiAction

# Several actions in the same enemy turn, one after another
# (e.g. Defend 10 + Fortified). The intention joins their texts with "+"
# and uses the colour of the first one.
#
#   EnemyMultiAction.new([EnemyDefendAction.new(), EnemyApplyStatusAction.new(func(): return FortifiedStatus.new())])

var actions: Array = []


func _init(p_actions: Array = []) -> void:
	actions = p_actions


func execute(enemy: Enemy) -> void:
	for a in actions:
		await a.execute(enemy)


func get_display_text(enemy: Enemy) -> String:
	var parts: Array = []
	for a in actions:
		parts.append(a.get_display_text(enemy))
	return " + ".join(parts)


func get_display_color() -> Color:
	return actions[0].get_display_color() if not actions.is_empty() else super.get_display_color()
