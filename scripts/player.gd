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
@onready var status_container: VBoxContainer = $StatusContainer   # the hovered status's panel (to the left)
var status_icons: HBoxContainer   # one icon per status, under the health bar
@onready var player_sprite: Sprite2D = $PlayerSprite
const UI_HELPER := preload("res://scripts/utils/ui_helper.gd")

# Statuses (buffs/debuffs). Same API as Enemy: add_status, remove_status,
# has_status, get_status, get_status_stacks… (see scripts/statuses/status.gd).
var statuses: StatusList = StatusList.new()
var active_statuses: Array[Status]:
	get:
		return statuses.active
var took_damage_last_turn: bool = false
# Strength = permanent Strength + this turn's Momentum. Writing it changes the permanent part.
var _base_strength: int = 0
var strength: int:
	get:
		return _base_strength + _strength_from_statuses()
	set(value):
		_base_strength = value - _strength_from_statuses()
# Extra cards drawn only at the start of the next turn (e.g. "draw 1 more next turn").
var _next_turn_draw: int = 0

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
	# Status icons: under the health bar, left to right (StatusIcon).
	status_icons = HBoxContainer.new()
	status_icons.name = "StatusIcons"
	status_icons.top_level = true
	status_icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_icons.add_theme_constant_override("separation", 4)
	add_child(status_icons)
	status_icons.global_position = player_original_position + Vector2(-72, 56)   # Under the feet, clear of the art.
	for chip_path in GameState.owned_chips:
		equip_chip(load(chip_path).new())
	if GameState.permanent_strength > 0:
		_apply_permanent_strength(GameState.permanent_strength)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func set_player_initial_health():
	# Max HP depends on the run's character (characters.gd).
	player_initial_hp = GameState.get_player_max_hp()
	player_max_shield = player_initial_hp
	player_current_hp = GameState.player_hp if GameState.player_hp > 0 else player_initial_hp
	player_health_bar.max_value = player_initial_hp
	player_health_bar.value = player_current_hp
	# Update numeric label (use helper)
	UI_HELPER.update_bar_label(player_health_label, player_current_hp, player_initial_hp)
	
	UI_HELPER.style_bar(player_health_bar, Color(0.85, 0.18, 0.25))
	UI_HELPER.style_bar_label(player_health_label)
	
	
func set_player_initial_shield() -> void:
	player_current_shield = 0 # Comienza sin escudo
	player_shield_bar.max_value = player_max_shield # Puedes cambiarlo después si quieres límite
	player_shield_bar.value = player_current_shield
	# Update numeric label (use helper, hide when zero)
	UI_HELPER.update_bar_label(player_shield_label, player_current_shield, player_max_shield, true)

	UI_HELPER.style_bar(player_shield_bar, Color(0.25, 0.65, 1.0), true)
	UI_HELPER.style_bar_label(player_shield_label)
	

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
		AudioManager.play_sfx("player_hurt")
		# Visual feedback: flash red and shake
		flash_damage()
		player_shake_animation()
	
	# If amount was 0 but shield was reduced, still show a small flash
	elif amount == 0:
		# Non-blocking flash for shield-only hits
		AudioManager.play_sfx("enemy_defend", -2.0, 1.4)
		flash_damage()
	
	
func reset_shield() -> void:
	player_current_shield = 0
	update_player_shield_display()


# Removes all the shield (Break).
func break_shield() -> void:
	if player_current_shield <= 0:
		return
	player_current_shield = 0
	update_player_shield_display()
	float_status_text("BREAK", Color(1.0, 0.4, 0.6, 1.0))


# Shield from a status or effect, with its visual (Plating…).
func gain_shield(amount: int) -> void:
	if amount <= 0:
		return
	CombatFX.shield_fx(get_parent(), player_sprite, amount)
	player_add_shield(amount)


# An enemy attack. Evade can cancel it; Thorns hits back.
func receive_attack(amount: int, attacker: Node = null) -> void:
	if not statuses.process_incoming_attack(self, attacker):
		return
	player_take_damage(amount)


# Damage from a status (enemy Thorns…). The shield absorbs it; it isn't an attack.
func take_status_damage(amount: int) -> void:
	player_take_damage(amount)


func float_status_text(text: String, col: Color) -> void:
	CombatFX.float_text(get_parent(), CombatFX.sprite_rect(player_sprite).get_center() + Vector2(0, -60), text, col)


# ── Turn hooks (called by CombatManager) ──────────────────────────────────────

# Start of the player's turn: pending statuses start, the shield resets
# (unless something like Fortified keeps it), then turn-start statuses (Plating…).
func begin_turn() -> void:
	statuses.activate_pending(self)
	if not statuses.keeps_shield(self):
		reset_shield()
	statuses.turn_start(self)
	refresh_statuses()


# End of the player's turn: statuses count down.
func end_turn() -> void:
	statuses.turn_end(self)
	refresh_statuses()


func add_draw_next_turn(amount: int) -> void:
	_next_turn_draw += amount


# Returns and clears the extra draw saved for this turn.
func take_next_turn_draw() -> int:
	var n := _next_turn_draw
	_next_turn_draw = 0
	return n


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


# Permanent Strength for this combat from a status (Fury…): no animation, just a
# floating text, so it can run inside the turn-start hooks.
func gain_strength(amount: int) -> void:
	if amount == 0:
		return
	_base_strength += amount
	_refresh_strength_status()
	float_status_text("+%d STRENGTH" % amount, Color(1.0, 0.7, 0.2, 1.0))


func add_strength(amount: int) -> void:
	_base_strength += amount
	_refresh_strength_status()
	await _bulk_up_anim.play(self, amount)


var _bulk_up_anim: BulkUpAnimation = BulkUpAnimation.new()


# Applies permanent strength silently (no animation) — used on scene load.
func _apply_permanent_strength(amount: int) -> void:
	_base_strength += amount
	_refresh_strength_status()


# The Strength box shows only the permanent part; Momentum has its own box.
func _refresh_strength_status() -> void:
	var desc := "+%d damage to all attacks." % _base_strength
	var s := get_status("Strength")
	if s:
		s.description = desc
	else:
		statuses.add(self, PlayerStatus.new("Strength", desc, Color(1.0, 0.7, 0.2, 1.0), -1))
	refresh_statuses()


# ── Status API (same names on Enemy) ──────────────────────────────────────────

# next_turn = true: the status starts at the beginning of the player's next turn.
func add_status(status: Status, next_turn: bool = false) -> bool:
	var ok := statuses.add(self, status, next_turn)
	refresh_statuses()
	return ok


func remove_status(status_name: String) -> void:
	if statuses.remove(self, status_name):
		refresh_statuses()


func has_status(status_name: String) -> bool:
	return statuses.has(status_name)


func get_status(status_name: String) -> Status:
	return statuses.get_status(status_name)


func get_status_stacks(status_name: String) -> int:
	return statuses.get_stacks(status_name)


# Strength given by statuses: Momentum.
func _strength_from_statuses() -> int:
	return get_status_stacks("Momentum")


# Damage of one of this fighter's attacks after its statuses (Weakened: −25 %, rounded down).
# Then the enemy's statuses (Exposed: +50 %, rounded up), so the cards show it too.
func modify_attack_damage(amount: int) -> int:
	amount = statuses.modify_attack_damage(self, amount)
	var enemy: Enemy = get_parent().get_node_or_null("Enemy") as Enemy if get_parent() else null
	if enemy != null and is_instance_valid(enemy):
		amount = enemy.modify_incoming_attack_damage(amount)
	return amount


# Damage of an attack against the player after its statuses (Exposed…).
func modify_incoming_attack_damage(amount: int) -> int:
	return statuses.modify_incoming_attack_damage(self, amount)


func refresh_statuses() -> void:
	_update_status_display()


func _update_status_display() -> void:
	statuses.render(status_container, status_icons)


func _on_do_player_damage_button_pressed() -> void:
	player_take_damage(3)


func _on_player_attack_animation_button_pressed() -> void:
	pass
