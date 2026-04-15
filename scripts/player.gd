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
@onready var status_container: VBoxContainer = $StatusContainer
@onready var player_sprite: Sprite2D = $PlayerSprite
const UI_HELPER := preload("res://scripts/utils/ui_helper.gd")

var active_statuses: Array[PlayerStatus] = []
var took_damage_last_turn: bool = false
var strength: int = 0

var active_chips: Array[Chip] = []
var extra_draw_cards: int = 0
signal chips_changed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_original_position = global_position
	set_player_initial_health()
	set_player_initial_shield()
	# Pin the status container to the left of the player's fixed world position.
	# top_level = true means it won't inherit the player's transform.
	status_container.global_position = player_original_position + Vector2(-200, -104)
	for chip_path in GameState.owned_chips:
		equip_chip(load(chip_path).new())
	if GameState.permanent_strength > 0:
		_apply_permanent_strength(GameState.permanent_strength)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func set_player_initial_health():
	player_current_hp = GameState.player_hp if GameState.player_hp > 0 else player_initial_hp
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
		took_damage_last_turn = true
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


func reset_riposte() -> void:
	took_damage_last_turn = false


func equip_chip(chip: Chip) -> void:
	active_chips.append(chip)
	chip.on_equipped(self)
	chips_changed.emit()


func remove_chip(chip_name: String) -> void:
	for i in range(active_chips.size()):
		if active_chips[i].chip_name == chip_name:
			active_chips[i].on_removed(self)
			active_chips.remove_at(i)
			chips_changed.emit()
			return


func player_add_shield(amount: int) -> void:
	player_current_shield += amount
	if player_current_shield > player_max_shield:
		player_current_shield = player_max_shield
	update_player_shield_display()


func update_player_hp_display() -> void:
	player_health_bar.value = player_current_hp
	UI_HELPER.update_bar_label(player_health_label, player_current_hp, player_initial_hp)
	GameState.player_hp = player_current_hp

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
	tween.tween_property(self, "position:x", player_original_position.x + shake_strength, AnimationConfig.t(shake_speed))
	tween.tween_property(self, "position:x", player_original_position.x - shake_strength, AnimationConfig.t(shake_speed))
	tween.tween_property(self, "position:x", player_original_position.x + shake_strength / 2, AnimationConfig.t(shake_speed))
	tween.tween_property(self, "position", player_original_position, AnimationConfig.t(shake_speed))
		

func flash_damage():
	# Creates a short red flash on the sprite to indicate damage.
	# Returns a yieldable state so callers can `await` it if needed.
	var t = create_tween()
	t.tween_property(player_sprite, "modulate", Color(1.0, 0.4, 0.4, 1.0), AnimationConfig.t(0.08))
	t.tween_property(player_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.14))

	return t.finished

func player_take_burn_damage(amount: int) -> void:
	if amount <= 0:
		return
	# Burn bypasses shield — it is internal damage from the slot itself
	player_current_hp = clamp(player_current_hp - amount, 0, player_initial_hp)
	took_damage_last_turn = true
	update_player_hp_display()
	await flash_burn()
	player_shake_animation()


func flash_burn() -> void:
	var t := create_tween()
	t.tween_property(player_sprite, "modulate", Color(1.0, 0.55, 0.05, 1.0), AnimationConfig.t(0.08))
	t.tween_property(player_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.18))
	await t.finished


func add_strength(amount: int) -> void:
	strength += amount
	# Update existing Strength status display, or create one if it doesn't exist yet.
	for s in active_statuses:
		if s.status_name == "Strength":
			s.description = "+%d damage to all attacks." % strength
			_update_status_display()
			await _bulk_up_anim.play(self, amount)
			return
	var status := PlayerStatus.new(
		"Strength",
		"+%d damage to all attacks." % strength,
		Color(1.0, 0.7, 0.2, 1.0),
		-1  # permanent for the whole combat
	)
	active_statuses.append(status)
	_update_status_display()
	await _bulk_up_anim.play(self, amount)


var _bulk_up_anim: BulkUpAnimation = BulkUpAnimation.new()


# Applies permanent strength silently (no animation) — used on scene load.
func _apply_permanent_strength(amount: int) -> void:
	strength += amount
	for s in active_statuses:
		if s.status_name == "Strength":
			s.description = "+%d damage to all attacks." % strength
			_update_status_display()
			return
	var status := PlayerStatus.new(
		"Strength",
		"+%d damage to all attacks." % strength,
		Color(1.0, 0.7, 0.2, 1.0),
		-1
	)
	active_statuses.append(status)
	_update_status_display()


func add_status(status: PlayerStatus) -> void:
	# If the same status type already exists, reset its duration instead of stacking
	for existing in active_statuses:
		if existing.status_name == status.status_name:
			existing.duration = max(existing.duration, status.duration)
			_update_status_display()
			return
	active_statuses.append(status)
	status.on_applied(self)
	_update_status_display()


func remove_status(status_name: String) -> void:
	for i in range(active_statuses.size()):
		if active_statuses[i].status_name == status_name:
			active_statuses[i].on_removed(self)
			active_statuses.remove_at(i)
			_update_status_display()
			return


func has_status(status_name: String) -> bool:
	for s in active_statuses:
		if s.status_name == status_name:
			return true
	return false


func tick_statuses() -> void:
	var expired: Array[String] = []
	for s in active_statuses:
		if s.tick():
			expired.append(s.status_name)
	for expired_name in expired:
		remove_status(expired_name)
	_update_status_display()


func _update_status_display() -> void:
	for child in status_container.get_children():
		child.queue_free()
	for s in active_statuses:
		var panel := PanelContainer.new()
		var stylebox := StyleBoxFlat.new()
		stylebox.bg_color = Color(0.22, 0.22, 0.25, 1.0)
		stylebox.border_width_left = 1
		stylebox.border_width_right = 1
		stylebox.border_width_top = 1
		stylebox.border_width_bottom = 1
		stylebox.border_color = s.color
		panel.add_theme_stylebox_override("panel", stylebox)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 4)
		margin.add_theme_constant_override("margin_right", 4)
		margin.add_theme_constant_override("margin_top", 2)
		margin.add_theme_constant_override("margin_bottom", 2)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(margin)

		var vbox := VBoxContainer.new()
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_theme_constant_override("separation", 1)
		margin.add_child(vbox)

		var title := Label.new()
		title.text = s.status_name + (" (%d)" % s.duration if s.duration >= 0 else "")
		title.add_theme_color_override("font_color", s.color)
		title.add_theme_font_size_override("font_size", UIConfig.STATUS_TITLE_FONT_SIZE)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(title)

		var desc := Label.new()
		desc.text = s.description
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(110, 0)
		desc.add_theme_font_size_override("font_size", UIConfig.STATUS_DESC_FONT_SIZE)
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(desc)

		status_container.add_child(panel)


func _on_do_player_damage_button_pressed() -> void:
	player_take_damage(3)


func _on_player_attack_animation_button_pressed() -> void:
	pass
