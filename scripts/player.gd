extends Node2D
class_name Player

#Player logic parameters
var player_initial_hp: int = 30
var player_current_hp: int
var player_current_shield: int

var player_max_hand_cards: int = 20
var player_max_slots: int = 5


#Player animation parameters
var player_original_position: Vector2
var tween: Tween

@onready var player_health_bar: ProgressBar = $PlayerHealthBar
@onready var enemy: Enemy

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_original_position = global_position
	enemy = get_parent().get_node("Enemy")
	set_player_initial_health()
	player_current_shield = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func set_player_initial_health():
	player_current_hp = player_initial_hp
	player_health_bar.max_value = player_initial_hp
	player_health_bar.value = player_current_hp
	
	#This is for testing purposes
	# Fondo gris
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.2, 0.2, 0.2)
	player_health_bar.add_theme_stylebox_override("background", bg_style)
	
	# Relleno rojo
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.8, 0.1, 0.1)
	player_health_bar.add_theme_stylebox_override("fill", fill_style)
	

func player_take_damage(amount: int) -> void:
	player_current_hp = clamp(player_current_hp - amount, 0, player_initial_hp)
	player_health_bar.value = player_current_hp
	player_shake_animation()


func player_shake_animation():
	if tween and tween.is_running():
		tween.kill()  # por si ya se estaba sacudiendo
	
	tween = create_tween()
	
	var shake_strength: float = 10.0  # cuánto se mueve
	var shake_speed: float = 0.05     # duración de cada sacudida
	
	# Movimientos rápidos izquierda/derecha y vuelta al centro
	tween.tween_property(self, "position:x", player_original_position.x + shake_strength, shake_speed)
	tween.tween_property(self, "position:x", player_original_position.x - shake_strength, shake_speed)
	tween.tween_property(self, "position:x", player_original_position.x + shake_strength / 2, shake_speed)
	tween.tween_property(self, "position", player_original_position, shake_speed)


#This has to change for every player action type (!)
func player_generic_attack_animation() -> void:
	if tween and tween.is_running():
		tween.kill()

	tween = create_tween()
	var attack_distance := 100.0
	var attack_speed := 0.12
	var impact_speed := 0.06
	var shake_strength := 10.0
	var tilt_angle := deg_to_rad(8)  # giro hacia la derecha (usar -8 si miras al otro lado)

	# 1️⃣ Avanza hacia la derecha (jugador)
	tween.tween_property(self, "position:x", player_original_position.x + attack_distance, attack_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# 2️⃣ Giro al impactar (tilt) -- ocurre justo después de haber avanzado
	tween.tween_property(self, "rotation", tilt_angle, impact_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	#Aqui se tiene que disparar la animacion del enemigo al recibir daño
	tween.tween_callback(func():
		if enemy:
			enemy.enemy_take_damage(3) #Este daño deberia depender del ataque
	)

	# 3️⃣ Pequeño temblor/impacto relativo mientras está adelantado
	#    Usamos .as_relative() para aplicar offsets respecto a la posición actual (adelantada).
	tween.tween_property(self, "position:x", -shake_strength, impact_speed).as_relative()\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:x", shake_strength * 2, impact_speed).as_relative()\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:x", -shake_strength, impact_speed).as_relative()\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 4️⃣ Vuelve la rotación a 0 antes de retroceder
	tween.tween_property(self, "rotation", 0.0, impact_speed)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# 5️⃣ Retrocede a la posición original
	tween.tween_property(self, "position:x", player_original_position.x, attack_speed * 1.5)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		
	await tween.finished
		

func _on_do_player_damage_button_pressed() -> void:
	player_take_damage(3)		


func _on_player_attack_animation_button_pressed() -> void:
	player_generic_attack_animation()
