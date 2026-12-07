extends Resource
class_name FlurryAnimation

# Each point of damage is one individual hit animation.
# params:
#   damage        : int   — hits per burst
#   burst_count   : int   — number of bursts (default 1, used by multi-hit cards)
#   attack_distance : float — how far the player advances before the flurry
#   attack_speed  : float — speed of the advance and retreat
#   hit_duration  : float — total duration of one individual hit (lunge + return)
#   hit_distance  : float — how far each individual lunge travels
#   burst_pause   : float — pause between bursts when burst_count > 1

func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	var damage: int = params.get("damage", 1)
	var burst_count: int = params.get("burst_count", 1)
	var attack_distance: float = params.get("attack_distance", AnimationConfig.PUNCH_ATTACK_DISTANCE)
	var attack_speed: float = params.get("attack_speed", AnimationConfig.ATTACK_SPEED)
	var hit_duration: float = params.get("hit_duration", AnimationConfig.HIT_DURATION)
	var hit_distance: float = params.get("hit_distance", AnimationConfig.PUNCH_HIT_DISTANCE)
	var burst_pause: float = params.get("burst_pause", AnimationConfig.BURST_PAUSE)

	# 1. Advance to combat range once
	var advance_tween := player.create_tween()
	advance_tween.tween_property(player, "position:x",
		player.player_original_position.x + attack_distance, AnimationConfig.t(attack_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await advance_tween.finished

	var combat_x := player.position.x

	# 2. Flurry bursts
	for burst in range(burst_count):
		for i in range(damage):
			var hit_tween := player.create_tween()
			var tilt_dir := 1.0 if i % 2 == 0 else -1.0

			# Quick lunge forward with slight tilt
			hit_tween.set_parallel(false)
			hit_tween.tween_property(player, "position:x",
				combat_x + hit_distance, AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			hit_tween.tween_property(player, "rotation",
				deg_to_rad(tilt_dir * 5.0), AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

			# Deal 1 damage on impact
			var per_hit_shake_speed: float = AnimationConfig.t(hit_duration * 0.2)
			hit_tween.tween_callback(func():
				AudioManager.play_sfx("punch")
				if enemy:
					enemy.enemy_take_damage(1, per_hit_shake_speed)
			)

			# Return to combat position
			hit_tween.tween_property(player, "position:x",
				combat_x, AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			hit_tween.tween_property(player, "rotation",
				0.0, AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

			await hit_tween.finished

		# Brief pause between bursts (skip after the last burst)
		if burst < burst_count - 1:
			await player.get_tree().create_timer(AnimationConfig.t(burst_pause)).timeout

	# 3. Retreat to original position once
	var retreat_tween := player.create_tween()
	retreat_tween.tween_property(player, "position:x",
		player.player_original_position.x, AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await retreat_tween.finished
