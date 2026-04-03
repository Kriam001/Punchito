extends Node2D
class_name Enemy

#Enemy logic values
var enemy_name: String = "Enemigo genérico"
var enemy_initial_hp: int = 10
var enemy_current_hp: int
var enemy_attack: int = 12
var pending_death: bool = false

#Enemy animation parameters
var enemy_original_position: Vector2
var tween: Tween
var flash_tween: Tween

#Combo display
var combo_count: int = 0
var combo_tween: Tween
@onready var combo_label: Label = $ComboLabel

@onready var enemy_health_bar: ProgressBar = $EnemyProgressBar
@onready var enemy_health_label: Label = $EnemyProgressBar/EnemyHealthLabel
const UI_HELPER := preload("res://scripts/utils/ui_helper.gd")
@onready var player: Player
@onready var enemy_sprite: Sprite2D = $EnemySprite

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	enemy_original_position = global_position
	player = get_parent().get_node("Player")
	set_enemy_initial_health()


func update_combo_display() -> void:
	combo_label.text = "Combo x%d" % combo_count
	combo_label.visible = true
	if combo_tween and combo_tween.is_running():
		combo_tween.kill()
	combo_label.scale = Vector2(1.4, 1.4)
	combo_tween = create_tween()
	combo_tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func reset_combo() -> void:
	combo_count = 0
	combo_label.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	

func set_enemy_initial_health():
	enemy_current_hp = enemy_initial_hp
	enemy_health_bar.max_value = enemy_initial_hp
	enemy_health_bar.value = enemy_current_hp
	# Update numeric label (use helper)
	UI_HELPER.update_bar_label(enemy_health_label, enemy_current_hp, enemy_initial_hp)
	#This is for testing purposes
	# Fondo gris
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.2, 0.2, 0.2)
	enemy_health_bar.add_theme_stylebox_override("background", bg_style)
	
	# Relleno rojo
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.8, 0.1, 0.1)
	enemy_health_bar.add_theme_stylebox_override("fill", fill_style)
	

func enemy_take_damage(amount: int, shake_speed: float = 0.05) -> void:
	combo_count += amount
	update_combo_display()
	enemy_current_hp = clamp(enemy_current_hp - amount, 0, enemy_initial_hp)
	enemy_health_bar.value = enemy_current_hp
	UI_HELPER.update_bar_label(enemy_health_label, enemy_current_hp, enemy_initial_hp)

	# Trigger slow-mo immediately on killing blow, before any animation awaits,
	# so the current punch tween's remaining steps (recoil, return) are already slowed.
	if enemy_current_hp == 0 and not pending_death:
		pending_death = true
		Engine.time_scale = 1.0 / AnimationConfig.SLOW_MO_FACTOR
		get_parent().get_node("CombatManager").restore_time_scale_after_delay()

	# Visual feedback: flash red and shake
	flash_damage()
	await enemy_shake_animation(shake_speed)


func enemy_shake_animation(shake_speed: float = 0.05) -> void:
	if tween and tween.is_running():
		tween.kill()

	tween = create_tween()

	var shake_strength: float = 10.0

	tween.tween_property(self , "position:x", enemy_original_position.x + shake_strength, AnimationConfig.t(shake_speed))
	tween.tween_property(self , "position:x", enemy_original_position.x - shake_strength, AnimationConfig.t(shake_speed))
	tween.tween_property(self , "position:x", enemy_original_position.x + shake_strength / 2, AnimationConfig.t(shake_speed))
	tween.tween_property(self , "position", enemy_original_position, AnimationConfig.t(shake_speed))

	await tween.finished


func flash_damage():
	# Short red tint on enemy sprite when damaged
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()
	enemy_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
	flash_tween = create_tween()
	flash_tween.tween_property(enemy_sprite, "modulate", Color(1.0, 0.4, 0.4, 1.0), AnimationConfig.t(0.05))
	flash_tween.tween_property(enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.06))

	return flash_tween.finished


func is_pending_death() -> bool:
	return pending_death


func is_dead() -> bool:
	return enemy_current_hp <= 0


func enemy_die() -> void:
	if tween and tween.is_running():
		tween.kill()

	var duration: float = AnimationConfig.t(0.4)
	tween = create_tween()
	tween.set_parallel(true) # ¡TODOS LOS TWEENS CORREN AL MISMO TIEMPO!

	# Fade sprite
	tween.tween_property(enemy_sprite, "modulate:a", 0.0, duration)

	# Fade barra y label
	if enemy_health_bar:
		tween.tween_property(enemy_health_bar, "modulate:a", 0.0, duration)
	if enemy_health_label:
		tween.tween_property(enemy_health_label, "modulate:a", 0.0, duration)

	# Sink
	tween.tween_property(self , "position:y", 20.0, duration).as_relative()

	await tween.finished
	queue_free()


#This has to change for every enemy action type (!)
func enemy_generic_attack_animation() -> void:
	if tween and tween.is_running():
		tween.kill()

	tween = create_tween()
	var attack_distance := -100.0
	var attack_speed := 0.12
	var impact_speed := 0.06
	var shake_strength := 10.0
	var tilt_angle := deg_to_rad(-8) # giro hacia la izquierda por ser enemigo (usar -8 si miras al otro lado)

	# 1️⃣ Avanza hacia la izquierda (enemigo)
	tween.tween_property(self , "position:x", enemy_original_position.x + attack_distance, AnimationConfig.t(attack_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# 2️⃣ Giro al impactar (tilt) -- ocurre justo después de haber avanzado
	tween.tween_property(self , "rotation", tilt_angle, AnimationConfig.t(impact_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	#Aqui se tiene que disparar la animacion del jugador al recibir daño
	tween.tween_callback(func():
		if player:
			player.player_take_damage(enemy_attack) # Este daño deberia depender del ataque
	)

	# 3️⃣ Pequeño temblor/impacto relativo mientras está adelantado
	tween.tween_property(self , "position:x", -shake_strength, AnimationConfig.t(impact_speed)).as_relative() \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self , "position:x", shake_strength * 2, AnimationConfig.t(impact_speed)).as_relative() \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self , "position:x", -shake_strength, AnimationConfig.t(impact_speed)).as_relative() \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 4️⃣ Vuelve la rotación a 0 antes de retroceder
	tween.tween_property(self , "rotation", 0.0, AnimationConfig.t(impact_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# 5️⃣ Retrocede a la posición original
	tween.tween_property(self , "position:x", enemy_original_position.x, AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		
	await tween.finished


func _on_do_enemy_damage_button_pressed() -> void:
	enemy_take_damage(3)


func _on_enemy_attack_animation_button_pressed() -> void:
	enemy_generic_attack_animation()
