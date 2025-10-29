extends Resource
class_name ShieldAnimation

func play(player: Player, amount: int) -> void:
	# Guardar estado original
	var original_modulate := player.modulate
	var original_scale := player.scale
	
	print("ANIMACION DE ESCUDO")

	# === TWEEN PRINCIPAL: BRILLO + ESCALA ===
	var tween = player.create_tween()
	#tween.set_parallel(true)  # Brillo y escala al mismo tiempo

	# 1. Brillo azul intenso
	tween.tween_property(player, "modulate", Color(0.4, 0.8, 1.3), 0.15)

	# 2. Escala ligera (inflado)
	tween.tween_property(player, "scale", original_scale * 1.15, 0.15)

	player.player_add_shield(amount)
	
	# === VOLVER A NORMAL + REBOTE ===
	# 3. Vuelve al normal
	tween.tween_property(player, "modulate", original_modulate, 0.25)
	tween.tween_property(player, "scale", original_scale, 0.25)

	# 4. REBOTE FINAL (pequeño "boing")
	tween.tween_property(player, "scale", original_scale * 0.95, 0.08)  # Se encoge un poco
	tween.tween_property(player, "scale", original_scale, 0.08)        # Vuelve al 100%

	# === ESPERAR A QUE TERMINE TODO ===
	await tween.finished
