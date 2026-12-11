extends Resource
class_name FlurryHeadbuttAnimation

# Headbutt flurry: Punchito ducks forward and its robot head shoots out on a
# spring neck, crashing into the enemy with an impact burst (see CombatFX).
# params:
#   damage          : int   — number of headbutt hits
#   attack_distance : float — how far the player advances before striking
#   attack_speed    : float — speed of the advance and retreat
#   hit_duration    : float — rhythm of the hits (lower = faster)
#   dip_distance    : float — how far forward the body dips on each hit
#   dip_height      : float — how far down the body dips on each hit

func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	var damage: int = params.get("damage", 1)
	# The card already applied Weakened, Exposed… (Card.get_value): no change here.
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
	var shake_speed: float = AnimationConfig.t(hit_duration * 0.2)

	# 2. One headbutt per damage point
	for i in range(damage):
		var tilt_dir := 1.0 if i % 2 == 0 else -1.0
		var dip := player.create_tween().set_parallel(true)
		dip.tween_property(player, "position",
			Vector2(combat_x + dip_distance * randf_range(0.7, 1.3), combat_y + dip_height * randf_range(0.6, 1.2)),
			AnimationConfig.t(hit_duration * 0.15)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		dip.tween_property(player, "rotation", deg_to_rad(10.0 + tilt_dir * 4.0),
			AnimationConfig.t(hit_duration * 0.12)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

		var s := CombatFX.strike("headbutt", player, enemy, i)
		await s.arrived
		CombatFX.land("headbutt", player, enemy, s, shake_speed)

		var back := player.create_tween().set_parallel(true)
		back.tween_property(player, "position", Vector2(combat_x, combat_y),
			AnimationConfig.t(hit_duration * 0.15)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		back.tween_property(player, "rotation", 0.0, AnimationConfig.t(hit_duration * 0.12)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await player.get_tree().create_timer(AnimationConfig.t(hit_duration * 0.38)).timeout

	# 3. Retreat
	var retreat_tween := player.create_tween()
	retreat_tween.tween_property(player, "position",
		Vector2(player.player_original_position.x, combat_y), AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	retreat_tween.parallel().tween_property(player, "rotation", 0.0, AnimationConfig.t(attack_speed))
	await retreat_tween.finished
