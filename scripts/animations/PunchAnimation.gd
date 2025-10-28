extends Resource
class_name PunchAnimation

func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	
	#var attack_distance := 100.0
	#var attack_speed := 0.12
	#var impact_speed := 0.06
	#var shake_strength := 10.0
	#var tilt_angle := deg_to_rad(8)  # giro hacia la derecha (usar -8 si miras al otro lado)
	
	var damage: int = params.get("damage", 0)
	var attack_distance: float = params.get("attack_distance", 100.0)
	var attack_speed: float = params.get("attack_speed", 0.12)
	var impact_speed: float = params.get("impact_speed", 0.06)
	var shake_strength: float = params.get("shake_strength", 10.0)
	var tilt_angle: float = deg_to_rad(params.get("tilt_angle", 8.0))
	
	var tween = player.create_tween()

	# 1️⃣ Avanza hacia la derecha (jugador)
	tween.tween_property(player, "position:x", player.player_original_position.x + attack_distance, attack_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# 2️⃣ Giro al impactar (tilt) -- ocurre justo después de haber avanzado
	tween.tween_property(player, "rotation", tilt_angle, impact_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	#Aqui se tiene que disparar la animacion del enemigo al recibir daño
	tween.tween_callback(func():
		if enemy:
			enemy.enemy_take_damage(damage) #Este daño deberia depender del ataque
	)

	# 3️⃣ Pequeño temblor/impacto relativo mientras está adelantado
	#    Usamos .as_relative() para aplicar offsets respecto a la posición actual (adelantada).
	tween.tween_property(player, "position:x", -shake_strength, impact_speed).as_relative()\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(player, "position:x", shake_strength * 2, impact_speed).as_relative()\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(player, "position:x", -shake_strength, impact_speed).as_relative()\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 4️⃣ Vuelve la rotación a 0 antes de retroceder
	tween.tween_property(player, "rotation", 0.0, impact_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# 5️⃣ Retrocede a la posición original
	tween.tween_property(player, "position:x", player.player_original_position.x, attack_speed * 1.5)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		
	await tween.finished
