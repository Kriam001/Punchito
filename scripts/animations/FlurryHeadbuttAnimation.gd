extends Resource
class_name FlurryHeadbuttAnimation

# Headbutt animation: player charges close, then bobs head down into the enemy
# on each hit (dipping forward-low instead of lunging horizontally like punches).
# params:
#   damage          : int   — number of headbutt hits
#   attack_distance : float — how far the player advances before striking
#   attack_speed    : float — speed of the advance and retreat
#   hit_duration    : float — duration of one full headbutt dip cycle
#   dip_distance    : float — how far forward the player dips on each hit
#   dip_height      : float — how far downward the player dips on each hit

func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	var damage: int = params.get("damage", 1)
	var attack_distance: float = params.get("attack_distance", AnimationConfig.PUNCH_ATTACK_DISTANCE + 20.0)
	var attack_speed: float = params.get("attack_speed", AnimationConfig.ATTACK_SPEED)
	var hit_duration: float = params.get("hit_duration", AnimationConfig.HIT_DURATION)
	var dip_distance: float = params.get("dip_distance", 18.0)
	var dip_height: float = params.get("dip_height", 10.0)

	# 1. Charge in close
	var advance_tween := player.create_tween()
	advance_tween.tween_property(player, "position:x",
		player.player_original_position.x + attack_distance, AnimationConfig.t(attack_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await advance_tween.finished

	var combat_x := player.position.x
	var combat_y := player.position.y

	# 2. One headbutt dip per damage point
	for i in range(damage):
		var tilt_dir := 1.0 if i % 2 == 0 else -1.0
		var hit_tween := player.create_tween()
		hit_tween.set_parallel(false)

		# Dip forward-and-down with a tilt — simulate driving the head into the enemy
		hit_tween.tween_property(player, "position",
			Vector2(combat_x + dip_distance, combat_y + dip_height),
			AnimationConfig.t(hit_duration * 0.15)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		hit_tween.tween_property(player, "rotation",
			deg_to_rad(tilt_dir * 12.0), AnimationConfig.t(hit_duration * 0.1)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

		# Deal damage at the lowest point
		var per_hit_shake_speed: float = AnimationConfig.t(hit_duration * 0.2)
		hit_tween.tween_callback(func():
			AudioManager.play_sfx("headbutt")
			if enemy:
				enemy.enemy_take_damage(1, per_hit_shake_speed)
		)

		# Snap back up to combat position
		hit_tween.tween_property(player, "position",
			Vector2(combat_x, combat_y),
			AnimationConfig.t(hit_duration * 0.15)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		hit_tween.tween_property(player, "rotation",
			0.0, AnimationConfig.t(hit_duration * 0.1)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

		await hit_tween.finished

	# 3. Retreat
	var retreat_tween := player.create_tween()
	retreat_tween.tween_property(player, "position:x",
		player.player_original_position.x, AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await retreat_tween.finished
