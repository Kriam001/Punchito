extends Resource
class_name KickAnimation


func play(player: Player, enemy: Enemy, params: Dictionary) -> void:
    var damage: int = params.get("damage", 0)
    # The card already applied Weakened, Exposed… (Card.get_value): no change here.
    var attack_distance: float = params.get("attack_distance", 120.0)
    var attack_speed: float = params.get("attack_speed", 0.12)
    var impact_speed: float = params.get("impact_speed", 0.06)
    var tilt_angle: float = params.get("tilt_angle", 0.1)


    # Avanzar hacia el objetivo
    var start_x = player.player_original_position.x
    var tween = player.create_tween()
    tween.tween_property(player, "position:x", start_x + attack_distance, attack_speed) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    await tween.finished

    # Impacto: inclinar, aplicar daño y volver la rotación
    var impact_tween = player.create_tween()
    # Hacemos un backflip hacia la izquierda en lugar de una inclinación positiva
    var jump_height: float = params.get("jump_height", 40.0)
    var flip_angle: float = - PI * tilt_angle # rotación negativa (hacia la izquierda), ~270 grados

    # 1) Girar hacia atrás (negativo) y elevarse
    impact_tween.tween_property(player, "rotation", flip_angle, impact_speed) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    impact_tween.tween_property(player, "position:y", -jump_height, impact_speed * 0.5).as_relative() \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

    # 2) Callback para aplicar daño en el punto de impacto
    impact_tween.tween_callback(func():
        if enemy:
            await enemy.enemy_take_damage(damage)
    )

    # 3) Bajar y volver la rotación a 0
    impact_tween.tween_property(player, "position:y", jump_height, impact_speed * 0.5).as_relative() \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
    impact_tween.tween_property(player, "rotation", 0.0, impact_speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

    await impact_tween.finished

    # Volver a la posición original
    var return_tween = player.create_tween()
    return_tween.tween_property(player, "position:x", start_x, attack_speed * 1.5) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
    await return_tween.finished
