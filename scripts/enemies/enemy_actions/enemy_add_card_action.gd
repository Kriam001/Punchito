extends EnemyAction
class_name EnemyAddCardAction

# Shuffles cards into the player's deck or discard pile for this combat only
# (Deck.add_card_to_combat). Used for Scrap cards such as Rusted scrap.
#
#   var junk := EnemyAddCardAction.new(EnemyAddCardAction.RUSTED_SCRAP, 2)

const RUSTED_SCRAP := "res://scenes/cards/scrap/rusted_scrap_card.tscn"
const JUNK_COL := Color(0.75, 0.5, 0.3, 1.0)

var scene_path: String = RUSTED_SCRAP
var count: int = 1
var pile: int = Deck.Pile.DISCARD


func _init(p_scene_path: String = RUSTED_SCRAP, p_count: int = 1, p_pile: int = Deck.Pile.DISCARD) -> void:
	scene_path = p_scene_path
	count = p_count
	pile = p_pile


func execute(enemy: Enemy) -> void:
	var deck = enemy.get_parent().get_node_or_null("Deck")
	if deck == null:
		return
	AudioManager.play_sfx("enemy_debuff")
	var t := enemy.create_tween()
	t.tween_property(enemy.enemy_sprite, "modulate", JUNK_COL, AnimationConfig.t(0.12))
	t.tween_property(enemy.enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	await t.finished
	await deck.add_card_to_combat(scene_path, pile, count)


func get_display_text(_enemy: Enemy) -> String:
	return "SCRAP  x%d" % count


func get_display_color() -> Color:
	return JUNK_COL
