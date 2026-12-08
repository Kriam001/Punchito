extends Chip
class_name ParallelProcessorChip

func _init() -> void:
	chip_name = "Parallel Processor"
	rarity = Card.Rarity.MYTHIC
	description = "Gain 1 extra normal execution per turn."
	color = Color(1.0, 0.75, 0.2, 1.0)

func on_equipped(_player: Player) -> void:
	var score_manager = _player.get_parent().get_node_or_null("ScoreManager") as ScoreManager
	if score_manager:
		score_manager.normal_executions_per_turn += 1

func on_removed(_player: Player) -> void:
	var score_manager = _player.get_parent().get_node_or_null("ScoreManager") as ScoreManager
	if score_manager:
		score_manager.normal_executions_per_turn -= 1
