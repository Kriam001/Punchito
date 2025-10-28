extends Resource
class_name PunchAnimation

#func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	#
	##var attack_distance := 100.0
	##var attack_speed := 0.12
	##var impact_speed := 0.06
	##var shake_strength := 10.0
	##var tilt_angle := deg_to_rad(8)  # giro hacia la derecha (usar -8 si miras al otro lado)
	#
	#var damage: int = params.get("damage", 0)
	#var punch_number: int = params.get("punch_number", 1)
	#var attack_distance: float = params.get("attack_distance", 100.0)
	#var attack_speed: float = params.get("attack_speed", 0.12)
	#var impact_speed: float = params.get("impact_speed", 0.06)
	#var shake_strength: float = params.get("shake_strength", 10.0)
	#var tilt_angle: float = deg_to_rad(params.get("tilt_angle", 8.0))
	#
	#var tween = player.create_tween()
#
	## 1️⃣ Avanza hacia la derecha (jugador)
	#tween.tween_property(player, "position:x", player.player_original_position.x + attack_distance, attack_speed)\
		#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
#
	#for i in range(punch_number):
	#
		## 2️⃣ Giro al impactar (tilt) -- ocurre justo después de haber avanzado
		#tween.tween_property(player, "rotation", tilt_angle, impact_speed)\
			#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
#
		##Aqui se tiene que disparar la animacion del enemigo al recibir daño
		#tween.tween_callback(func():
			#if enemy:
				#await enemy.enemy_take_damage(damage) #Este daño deberia depender del ataque
		#)
#
		## 3️⃣ Pequeño temblor/impacto relativo mientras está adelantado
		##    Usamos .as_relative() para aplicar offsets respecto a la posición actual (adelantada).
		#tween.tween_property(player, "position:x", -shake_strength, impact_speed).as_relative()\
			#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		#tween.tween_property(player, "position:x", shake_strength * 2, impact_speed).as_relative()\
			#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		#tween.tween_property(player, "position:x", -shake_strength, impact_speed).as_relative()\
			#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
#
	## 4️⃣ Vuelve la rotación a 0 antes de retroceder
	#tween.tween_property(player, "rotation", 0.0, impact_speed)\
		#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
#
	## 5️⃣ Retrocede a la posición original
	#tween.tween_property(player, "position:x", player.player_original_position.x, attack_speed * 1.5)\
		#.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		#
	#await tween.finished
	
func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
	var damage: int = params.get("damage", 0)
	var punch_number: int = params.get("punch_number", 1)
	var attack_distance: float = params.get("attack_distance", 100.0)
	var attack_speed: float = params.get("attack_speed", 0.12)
	var impact_speed: float = params.get("impact_speed", 0.06)
	var shake_strength: float = params.get("shake_strength", 10.0)
	var tilt_angle: float = deg_to_rad(params.get("tilt_angle", 8.0))

	# === 1. AVANZAR UNA VEZ ===
	var tween = player.create_tween()
	tween.tween_property(player, "position:x", player.player_original_position.x + attack_distance, attack_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished

	# === 2. REPETIR CADA PUÑETAZO (con await) ===
	for i in range(punch_number):
		# Crear un nuevo tween para cada puñetazo
		var punch_tween = player.create_tween()

		# 2.1 Giro hacia adelante
		punch_tween.tween_property(player, "rotation", tilt_angle, impact_speed)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

		# 2.2 Daño al enemigo (con await si tiene animación)
		punch_tween.tween_callback(func():
			if enemy:
				# Si enemy_take_damage es async (devuelve awaitable), espera
				await enemy.enemy_take_damage(damage)
		)

		# 2.3 Temblor (3 sacudidas)
		punch_tween.tween_property(player, "position:x", -shake_strength, impact_speed).as_relative()\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		punch_tween.tween_property(player, "position:x", shake_strength * 2, impact_speed).as_relative()\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		punch_tween.tween_property(player, "position:x", -shake_strength, impact_speed).as_relative()\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		# 2.4 Volver rotación a 0
		punch_tween.tween_property(player, "rotation", 0.0, impact_speed)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

		# ESPERAR a que termine este puñetazo antes del siguiente
		await punch_tween.finished

	# === 3. RETROCEDER UNA VEZ ===
	var return_tween = player.create_tween()
	return_tween.tween_property(player, "position:x", player.player_original_position.x, attack_speed * 1.5)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await return_tween.finished
