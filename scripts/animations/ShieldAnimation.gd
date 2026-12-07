extends Resource
class_name ShieldAnimation

func play(player: Player, amount: int) -> void:
	# Guardar estado original
	var original_modulate := player.modulate
	var original_scale := player.scale
	
	print("ANIMACION DE ESCUDO")
	AudioManager.play_sfx("shield")

	# === TWEEN PRINCIPAL: BRILLO + ESCALA ===
	var tween = player.create_tween()
	#tween.set_parallel(true)  # Brillo y escala al mismo tiempo

	# 1. Brillo azul intenso
	tween.tween_property(player, "modulate", Color(0.4, 0.8, 1.3), AnimationConfig.t(0.15))

	# 2. Escala ligera (inflado)
	tween.tween_property(player, "scale", original_scale * 1.15, AnimationConfig.t(0.15))

	player.player_add_shield(amount)

	# === VOLVER A NORMAL + REBOTE ===
	# 3. Vuelve al normal
	tween.tween_property(player, "modulate", original_modulate, AnimationConfig.t(0.2))
	tween.tween_property(player, "scale", original_scale, AnimationConfig.t(0.2))

	# 4. REBOTE FINAL (pequeño "boing")
	tween.tween_property(player, "scale", original_scale * 0.95, AnimationConfig.t(0.1))
	tween.tween_property(player, "scale", original_scale, AnimationConfig.t(0.1))

	# === ESPERAR A QUE TERMINE TODO ===
	await tween.finished
