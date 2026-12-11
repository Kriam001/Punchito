extends Resource
class_name FlurryAnimation

# Punch flurry: each point of damage is one fist that shoots out of Punchito on a
# spring arm, hits the enemy with an impact burst and snaps back (see CombatFX).
# params:
#   damage          : int   — hits per burst
#   burst_count     : int   — number of bursts (default 1, used by multi-hit cards)
#   attack_distance : float — how far the player advances before the flurry
#   attack_speed    : float — speed of the advance and retreat
#   hit_duration    : float — rhythm of the hits (lower = faster)
#   hit_distance    : float — how far the body leans into each punch
#   burst_pause     : float — pause between bursts when burst_count > 1

func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	var damage: int = params.get("damage", 1)
	var burst_count: int = params.get("burst_count", 1)
	var attack_distance: float = params.get("attack_distance", AnimationConfig.PUNCH_ATTACK_DISTANCE)
	var attack_speed: float = params.get("attack_speed", AnimationConfig.ATTACK_SPEED)
	var hit_duration: float = params.get("hit_duration", AnimationConfig.HIT_DURATION)
	var hit_distance: float = params.get("hit_distance", AnimationConfig.PUNCH_HIT_DISTANCE)
	var burst_pause: float = params.get("burst_pause", AnimationConfig.BURST_PAUSE)

	# 1. Step into range once
	var advance_tween := player.create_tween()
	advance_tween.tween_property(player, "position:x",
		player.player_original_position.x + attack_distance, AnimationConfig.t(attack_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await advance_tween.finished

	var combat_x := player.position.x
	var shake_speed: float = AnimationConfig.t(hit_duration * 0.2)
	var n := 0
	# Weakened & co. cut the hits of this execution (one attack = all its bursts).
	var allowed: int = damage * burst_count   # Final hits: the card applied Weakened, Exposed…

	# 2. Flurry bursts
	for burst in range(burst_count):
		for i in range(damage):
			if n >= allowed:
				break
			var tilt_dir := 1.0 if n % 2 == 0 else -1.0
			# Body leans into the punch while the fist flies.
			var lean := player.create_tween().set_parallel(true)
			lean.tween_property(player, "position:x", combat_x + hit_distance * randf_range(0.7, 1.3),
				AnimationConfig.t(hit_duration * 0.12)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			lean.tween_property(player, "rotation", deg_to_rad(tilt_dir * randf_range(4.0, 7.0)),
				AnimationConfig.t(hit_duration * 0.12)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

			var s := CombatFX.strike("punch", player, enemy, n)
			await s.arrived
			CombatFX.land("punch", player, enemy, s, shake_speed)

			var back := player.create_tween().set_parallel(true)
			back.tween_property(player, "position:x", combat_x, AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			back.tween_property(player, "rotation", 0.0, AnimationConfig.t(hit_duration * 0.15)) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			# The next fist leaves while this one is still springing back.
			await player.get_tree().create_timer(AnimationConfig.t(hit_duration * 0.3)).timeout
			n += 1

		if n >= allowed:
			break
		if burst < burst_count - 1:
			await player.get_tree().create_timer(AnimationConfig.t(burst_pause)).timeout

	# 3. Retreat once
	var retreat_tween := player.create_tween()
	retreat_tween.tween_property(player, "position:x",
		player.player_original_position.x, AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	retreat_tween.parallel().tween_property(player, "rotation", 0.0, AnimationConfig.t(attack_speed))
	await retreat_tween.finished
