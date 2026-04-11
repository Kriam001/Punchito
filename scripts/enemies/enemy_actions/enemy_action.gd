extends RefCounted
class_name EnemyAction

# Base class for all enemy actions.
# Subclasses override execute() and the display methods.


func execute(enemy: Enemy) -> void:
	await enemy.get_tree().process_frame


func get_display_text(_enemy: Enemy) -> String:
	return "ACTION"


func get_display_color() -> Color:
	return Color(1.0, 1.0, 1.0, 1.0)
