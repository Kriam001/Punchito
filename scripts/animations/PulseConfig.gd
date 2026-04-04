extends Object

# How long the scale-up phase of a pulse takes (seconds).
const UP_DURATION: float = 0.15
# How long the scale-down (return) phase of a pulse takes (seconds).
const DOWN_DURATION: float = 0.15

# Peak scale for a card pulse.
const CARD_SCALE: float = 1.2
# Peak scale for a slot pulse.
const SLOT_SCALE: float = 1.1
# Peak scale for a chip port pulse.
const CHIP_SCALE: float = 1.3

# Shared pulse helper — scales node to peak then back to its original scale.
# Respects AnimationConfig.t() so sequence_speed and slow_mo apply.
# Returns the tween so callers can await tween.finished if needed.
static func play(node: Node, peak_scale: float) -> Tween:
	var original_scale: Vector2 = node.scale
	var tween := node.create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "scale", original_scale * peak_scale, AnimationConfig.t(UP_DURATION))
	tween.tween_property(node, "scale", original_scale,              AnimationConfig.t(DOWN_DURATION))
	return tween
