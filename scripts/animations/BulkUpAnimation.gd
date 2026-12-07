extends Resource
class_name BulkUpAnimation

# Strength gain: Punchito powers up in a golden flame aura with a ground
# shockwave and rising arrows (see CombatFX.strength_fx).

func play(player: Player, amount: int) -> void:
	var sprite := player.player_sprite
	var base_scale := sprite.scale
	AudioManager.play_sfx("strength")

	# 1. Wind up: squat down.
	var t := player.create_tween()
	t.tween_property(sprite, "scale", Vector2(base_scale.x * 1.1, base_scale.y * 0.86), AnimationConfig.t(0.1)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await t.finished

	# 2. Burst of power: flames, shockwave, golden flash and puff up.
	CombatFX.strength_fx(player.get_parent(), sprite, amount)
	var t2 := player.create_tween()
	t2.tween_property(sprite, "scale", base_scale * 1.22, AnimationConfig.t(0.14)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t2.parallel().tween_property(sprite, "modulate", Color(1.7, 1.15, 0.2), AnimationConfig.t(0.14))
	# Quick power tremble.
	for i in range(4):
		t2.tween_property(sprite, "rotation", deg_to_rad(2.5 if i % 2 == 0 else -2.5), AnimationConfig.t(0.04))
	t2.tween_property(sprite, "rotation", 0.0, AnimationConfig.t(0.04))
	# 3. Settle back with a small bounce.
	t2.tween_property(sprite, "scale", base_scale * 1.04, AnimationConfig.t(0.18)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t2.tween_property(sprite, "scale", base_scale, AnimationConfig.t(0.12)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t2.parallel().tween_property(sprite, "modulate", Color.WHITE, AnimationConfig.t(0.25))
	await t2.finished
	await player.get_tree().create_timer(AnimationConfig.t(0.2)).timeout
