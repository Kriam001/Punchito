extends Status
class_name StunnedStatus

# Stunned: the holder skips its next turn entirely; the turn passes to the opponent.
# Player or enemy. While it lasts, stars spin around the holder's head (StunStars).
#   Enemy: its action of that turn is lost (the pattern moves on); a charge in
#     progress is lost too. The weakness combo gives it (Enemy._stun_from_weakness).
#   Player: no cards are drawn and the turn ends by itself.
# It lasts 1 turn of the holder and counts down at the end of that skipped turn,
# so give it during the opponent's turn: add_status(StunnedStatus.new()).
# To stun a fighter during its own turn, use add_status(StunnedStatus.new(), true)
# so it waits for its next turn. Applying it again changes nothing (no stacks).

const STUN_COL := Color(1.0, 0.9, 0.35, 1.0)

var _stars: Node2D = null


func _init(p_duration: int = 1) -> void:
	super._init("Stunned", "", STUN_COL, p_duration, 0)


func get_description() -> String:
	return "Skips its next turn."


func on_applied(holder: Node) -> void:
	var sprite: Sprite2D = holder.enemy_sprite if holder is Enemy else holder.player_sprite
	_stars = StunStars.new()
	_stars.sprite = sprite
	holder.add_child(_stars)
	holder.float_status_text("STUNNED", STUN_COL)
	if holder is Enemy:
		holder.on_stunned()


func on_removed(_holder: Node) -> void:
	if is_instance_valid(_stars):
		_stars.queue_free()
	_stars = null
