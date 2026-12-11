extends Resource
class_name FlurryKickAnimation

# Kick flurry: Punchito hops and a boot sweeps out on a spring leg in an arc,
# smashing into the enemy with an impact burst (see CombatFX).
# params:
#   damage          : int   — hits per burst
#   burst_count     : int   — number of bursts (default 1, used by multi-hit cards)
#   attack_distance : float — how far the player advances before the kicks
#   attack_speed    : float — speed of the advance and retreat
#   hit_duration    : float — rhythm of the kicks (lower = faster)
#   jump_height     : float — how high Punchito hops on each kick
#   tilt_angle      : float — body rotation during a kick (radians)
#   burst_pause     : float — pause between bursts when burst_count > 1

func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	var damage: int = params.get("damage", 1)
	var burst_count: int = params.get("burst_count", 1)
	var attack_distance: float = params.get("attack_distance", AnimationConfig.KICK_ATTACK_DISTANCE)
	var attack_speed: float = params.get("attack_speed", AnimationConfig.ATTACK_SPEED)
	var hit_duration: float = params.get("hit_duration", AnimationConfig.HIT_DURATION)
	var jump_height: float = params.get("jump_height", AnimationConfig.KICK_JUMP_HEIGHT)
	var tilt_angle: float = params.get("tilt_angle", AnimationConfig.KICK_TILT_ANGLE)
	var burst_pause: float = params.get("burst_pause", AnimationConfig.BURST_PAUSE)

	# 1. Step into range once
	var advance_tween := player.create_tween()
	advance_tween.tween_property(player, "position:x",
		player.player_original_position.x + attack_distance, AnimationConfig.t(attack_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await advance_tween.finished

	var combat_y := player.position.y
	var shake_speed: float = AnimationConfig.t(hit_duration * 0.2)
	var n := 0
	# Weakened & co. cut the hits of this execution (one attack = all its bursts).
	var allowed: int = damage * burst_count   # Final hits: the card applied Weakened, Exposed…

	# 2. Kick bursts
	for burst in range(burst_count):
		for i in range(damage):
			if n >= allowed:
				break
			var tilt_dir := 1.0 if n % 2 == 0 else -1.0
			# Hop and lean back while the leg swings.
			var hop := player.create_tween().set_parallel(true)
			hop.tween_property(player, "position:y", combat_y - jump_height * randf_range(0.7, 1.3),
				AnimationConfig.t(hit_duration * 0.15)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			hop.tween_property(player, "rotation", -tilt_dir * tilt_angle * randf_range(0.6, 1.0),
				AnimationConfig.t(hit_duration * 0.15)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

			var s := CombatFX.strike("kick", player, enemy, n)
			await s.arrived
			CombatFX.land("kick", player, enemy, s, shake_speed)

			var land := player.create_tween().set_parallel(true)
			land.tween_property(player, "position:y", combat_y, AnimationConfig.t(hit_duration * 0.18)) \
				.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			land.tween_property(player, "rotation", 0.0, AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			await player.get_tree().create_timer(AnimationConfig.t(hit_duration * 0.36)).timeout
			n += 1

		if n >= allowed:
			break
		if burst < burst_count - 1:
			await player.get_tree().create_timer(AnimationConfig.t(burst_pause)).timeout

	# 3. Retreat once
	var retreat_tween := player.create_tween()
	retreat_tween.tween_property(player, "position",
		Vector2(player.player_original_position.x, combat_y), AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	retreat_tween.parallel().tween_property(player, "rotation", 0.0, AnimationConfig.t(attack_speed))
	await retreat_tween.finished
