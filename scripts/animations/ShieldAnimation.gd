extends Resource
class_name ShieldAnimation

# Shield gain: a hexagonal energy dome closes around Punchito, a shield emblem
# pops out and blue cells drift upward (see CombatFX.shield_fx).

func play(player: Player, amount: int) -> void:
	AudioManager.play_sfx("shield")
	var sprite := player.player_sprite
	var base_scale := sprite.scale
	CombatFX.shield_fx(player.get_parent(), sprite, amount)

	# Brace: crouch a little, then stand tall with a blue glow.
	var t := player.create_tween()
	t.tween_property(sprite, "scale", Vector2(base_scale.x * 1.08, base_scale.y * 0.92), AnimationConfig.t(0.09)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sprite, "modulate", Color(0.55, 0.9, 1.5), AnimationConfig.t(0.09))
	t.tween_callback(func() -> void: player.player_add_shield(amount))
	t.tween_property(sprite, "scale", base_scale * 1.06, AnimationConfig.t(0.12)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "scale", base_scale, AnimationConfig.t(0.16)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_property(sprite, "modulate", Color.WHITE, AnimationConfig.t(0.3))
	await t.finished
	# Let the dome finish dissolving before the next card.
	await player.get_tree().create_timer(AnimationConfig.t(0.2)).timeout
