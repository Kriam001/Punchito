extends Node2D
class_name Player

#Player logic parameters
var player_initial_hp: int = 30
var player_current_hp: int
var player_current_shield: int
var player_max_shield: int = player_initial_hp

var player_max_hand_cards: int = 10
var player_max_slots: int = 5


#Player animation parameters
var player_original_position: Vector2
var tween: Tween

@onready var player_health_bar: ProgressBar = $PlayerHealthBar
@onready var player_shield_bar: ProgressBar = $PlayerShieldBar
@onready var player_health_label: Label = $PlayerHealthBar/PlayerHealthLabel
@onready var player_shield_label: Label = $PlayerShieldBar/PlayerShieldLabel
@onready var enemy: Enemy
@onready var player_sprite: Sprite2D = $PlayerSprite
const UI_HELPER := preload("res://scripts/utils/ui_helper.gd")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_original_position = global_position
	enemy = get_parent().get_node("Enemy")
	set_player_initial_health()
	set_player_initial_shield()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func set_player_initial_health():
	player_current_hp = player_initial_hp
	player_health_bar.max_value = player_initial_hp
	player_health_bar.value = player_current_hp
	# Update numeric label (use helper)
	UI_HELPER.update_bar_label(player_health_label, player_current_hp, player_initial_hp)
	
	#This is for testing purposes
	# Fondo gris
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.2, 0.2, 0.2)
	player_health_bar.add_theme_stylebox_override("background", bg_style)
	
	# Relleno rojo
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.8, 0.1, 0.1)
	player_health_bar.add_theme_stylebox_override("fill", fill_style)
	
	
func set_player_initial_shield() -> void:
	player_current_shield = 0 # Comienza sin escudo
	player_shield_bar.max_value = player_max_shield # Puedes cambiarlo después si quieres límite
	player_shield_bar.value = player_current_shield
	# Update numeric label (use helper, hide when zero)
	UI_HELPER.update_bar_label(player_shield_label, player_current_shield, player_max_shield, true)

	# === ESTILO DE FONDO: TRANSPARENTE ===
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0, 0, 0, 0) # Totalmente transparente
	player_shield_bar.add_theme_stylebox_override("background", bg_style)

	# === ESTILO DE RELLENO: AZUL CLARO ===
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.3, 0.7, 1.0) # Azul claro (ajusta si quieres más claro)
	fill_style.border_color = Color(0.1, 0.5, 0.9) # Borde más oscuro
	player_shield_bar.add_theme_stylebox_override("fill", fill_style)
	

func player_take_damage(amount: int) -> void:
	if amount <= 0:
		return
		
	if player_current_shield > 0:
		var shield_damage = min(amount, player_current_shield)
		player_current_shield -= shield_damage
		amount -= shield_damage
		update_player_shield_display()
		#Aqui se podria añadir una animacion de escudo rompiendose
	
	#Daño sobrante despues de haber absorbido algo el escudo
	if amount > 0:
		player_current_hp = clamp(player_current_hp - amount, 0, player_initial_hp)
		update_player_hp_display()
		# Visual feedback: flash red and shake
		flash_damage()
		player_shake_animation()
	
	# If amount was 0 but shield was reduced, still show a small flash
	elif amount == 0:
		# Non-blocking flash for shield-only hits
		flash_damage()
	
	
func reset_shield() -> void:
	player_current_shield = 0
	update_player_shield_display()


func player_add_shield(amount: int) -> void:
	player_current_shield += amount
	if player_current_shield > player_max_shield:
		player_current_shield = player_max_shield
	update_player_shield_display()


func update_player_hp_display() -> void:
	player_health_bar.value = player_current_hp
	UI_HELPER.update_bar_label(player_health_label, player_current_hp, player_initial_hp)

func update_player_shield_display() -> void:
	player_shield_bar.value = player_current_shield
	UI_HELPER.update_bar_label(player_shield_label, player_current_shield, player_max_shield, true)


func player_shake_animation():
	if tween and tween.is_running():
		tween.kill() # por si ya se estaba sacudiendo
	
	tween = create_tween()
	
	var shake_strength: float = 10.0 # cuánto se mueve
	var shake_speed: float = 0.05 # duración de cada sacudida
	
	# Movimientos rápidos izquierda/derecha y vuelta al centro
	tween.tween_property(self, "position:x", player_original_position.x + shake_strength, shake_speed)
	tween.tween_property(self, "position:x", player_original_position.x - shake_strength, shake_speed)
	tween.tween_property(self, "position:x", player_original_position.x + shake_strength / 2, shake_speed)
	tween.tween_property(self, "position", player_original_position, shake_speed)
		

func flash_damage():
	# Creates a short red flash on the sprite to indicate damage.
	# Returns a yieldable state so callers can `await` it if needed.
	var t = create_tween()
	var original = player_sprite.modulate
	# Quick red tint then back
	t.tween_property(player_sprite, "modulate", Color(1.0, 0.4, 0.4, 1.0), 0.08)
	t.tween_property(player_sprite, "modulate", original, 0.14)

	return t.finished

func player_take_burn_damage(amount: int) -> void:
	if amount <= 0:
		return
	# Burn bypasses shield — it is internal damage from the slot itself
	player_current_hp = clamp(player_current_hp - amount, 0, player_initial_hp)
	update_player_hp_display()
	await flash_burn()
	player_shake_animation()


func flash_burn() -> void:
	var t := create_tween()
	var original := player_sprite.modulate
	t.tween_property(player_sprite, "modulate", Color(1.0, 0.55, 0.05, 1.0), 0.08)
	t.tween_property(player_sprite, "modulate", original, 0.18)
	await t.finished


func _on_do_player_damage_button_pressed() -> void:
	player_take_damage(3)


func _on_player_attack_animation_button_pressed() -> void:
	pass
