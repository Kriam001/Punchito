extends Resource
class_name BulkUpAnimation

const STRENGTH_COLOR := Color(1.0, 0.7, 0.2, 1.0)

func play(player: Player, amount: int) -> void:
	var original_scale := player.player_sprite.scale

	AudioManager.play_sfx("strength")

	# 1. Flash golden and puff up.
	var t := player.create_tween()
	t.set_parallel(true)
	t.tween_property(player.player_sprite, "modulate", Color(1.6, 1.1, 0.1, 1.0), AnimationConfig.t(0.12))
	t.tween_property(player.player_sprite, "scale", original_scale * 1.22, AnimationConfig.t(0.12)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

	# 2. Floating "+N STR" label rises above the player then fades out.
	var label := Label.new()
	label.text = "+%d STR" % amount
	label.add_theme_color_override("font_color", STRENGTH_COLOR)
	label.add_theme_font_size_override("font_size", 16)
	label.z_index = 200
	label.z_as_relative = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.get_parent().add_child(label)
	label.global_position = player.player_sprite.global_position + Vector2(-24, -80)

	var lt := player.create_tween()
	lt.set_parallel(true)
	lt.tween_property(label, "global_position:y", label.global_position.y - 40, AnimationConfig.t(0.55)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	lt.tween_property(label, "modulate:a", 0.0, AnimationConfig.t(0.55)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# 3. Settle back to normal scale with a small bounce.
	var t2 := player.create_tween()
	t2.tween_property(player.player_sprite, "scale", original_scale * 1.05, AnimationConfig.t(0.18)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t2.tween_property(player.player_sprite, "scale", original_scale, AnimationConfig.t(0.12)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t2.tween_property(player.player_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.18))
	await t2.finished

	await lt.finished
	label.queue_free()
