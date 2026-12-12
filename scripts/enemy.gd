extends Node2D
class_name Enemy

enum Intention { ATTACK, DEFEND, DEBUFF, BUFF }

signal weakness_combo_triggered

# Enemy logic values
var enemy_name: String = "Enemigo genérico"
var enemy_initial_hp: int = 10
var enemy_current_hp: int
var enemy_attack: int = 12
var enemy_defend: int = 8
var enemy_shield: int = 0
# Strength = permanent Strength + this turn's Momentum. Writing it changes the permanent part.
var _base_strength: int = 0
var strength: int:
	get:
		return _base_strength + _strength_from_statuses()
	set(value):
		_base_strength = value - _strength_from_statuses()
# Statuses (buffs/debuffs). Same API as Player: add_status, remove_status,
# has_status, get_status, get_status_stacks… (see scripts/statuses/status.gd).
var statuses: StatusList = StatusList.new()
var status_container: VBoxContainer   # the hovered status's panel (to the right)
var status_icons: HBoxContainer       # one icon per status, under the health bar
# True while every hit of the current card execution is being evaded.
var _evading_this_card: bool = false
var pending_death: bool = false
var weakness_combo: Array[Types.CardSlotType] = []
var _weakness_display_nodes: Array[Node] = []
var _combo_badge_labels: Array[TextureRect] = []
const WEAKNESS_ICON_SIZE: float = 18.0
var _combo_progress: int = 0
# Stagger: each weakness combo fills stagger_per_combo % of the bar (and leaves the
# enemy Exposed); at 100 % the enemy is stunned and the bar empties when the
# stunned turn is over. Tougher enemies can set a lower stagger_per_combo.
const STAGGER_MAX: int = 100
var stagger_per_combo: int = 50
var stagger: int = 0
var _stagger_bar: StaggerBar = null
var damage_dealt_this_card: bool = false
var current_card_type: Types.CardSlotType = Types.CardSlotType.NOTHING

# Action pattern system.
# intro_pattern plays once at the start, then loop_pattern repeats.
var intro_pattern: Array = []
var loop_pattern: Array = []
var _action_index: int = 0
var _intro_done: bool = false
# Charged actions (EnemyChargedAction): true between the charging turn and the
# turn the action runs. Completing the weakness combo meanwhile interrupts it.
var _charging: bool = false
var _charge_aura: Node2D = null

# Enemy animation parameters
var enemy_original_position: Vector2
var tween: Tween
var flash_tween: Tween

# Combo display
var combo_count: int = 0
var combo_tween: Tween
@onready var combo_label: Label = $ComboLabel

@onready var _name_label: Label = $NameLabel
@onready var _intention_bg: Control = $IntentionBg
@onready var _intention_label: Label = $IntentionLabel
@onready var _weakness_bg: Control = $WeaknessBg
@onready var _weakness_label: Label = $WeaknessLabel

@onready var enemy_health_bar: ProgressBar = $EnemyProgressBar
@onready var enemy_health_label: Label = $EnemyProgressBar/EnemyHealthLabel
@onready var enemy_shield_bar: ProgressBar = $EnemyShieldBar
@onready var enemy_shield_label: Label = $EnemyShieldBar/EnemyShieldLabel
const UI_HELPER := preload("res://scripts/utils/ui_helper.gd")
@onready var player: Player
@onready var enemy_sprite: Sprite2D = $EnemySprite


func _ready() -> void:
	enemy_original_position = global_position
	player = get_parent().get_node("Player")
	weakness_combo_triggered.connect(_on_weakness_combo_triggered_chips)
	set_enemy_initial_health()
	set_enemy_initial_shield()
	_name_label.text = enemy_name
	_update_intention_display()
	_build_weakness_badges()
	_build_status_container()


# ── Pattern helpers ───────────────────────────────────────────────────────────

func _get_current_action():
	if not _intro_done and not intro_pattern.is_empty():
		return intro_pattern[_action_index]
	if loop_pattern.is_empty():
		return null
	return loop_pattern[_action_index % loop_pattern.size()]


func _advance_action() -> void:
	if not _intro_done and not intro_pattern.is_empty():
		_action_index += 1
		if _action_index >= intro_pattern.size():
			_intro_done = true
			_action_index = 0
	elif not loop_pattern.is_empty():
		_action_index = (_action_index + 1) % loop_pattern.size()


# ── Weakness display ──────────────────────────────────────────────────────────

func _build_weakness_badges() -> void:
	if weakness_combo.is_empty():
		_weakness_bg.visible = false
		_weakness_label.visible = false
		return

	_weakness_display_nodes.append(_weakness_bg)
	_weakness_display_nodes.append(_weakness_label)

	var x_offset: float = _weakness_label.offset_right + 2.0
	var row_height: float = _weakness_label.offset_bottom - _weakness_label.offset_top
	for slot_type in weakness_combo:
		var badge := TextureRect.new()
		badge.texture = PartIcons.texture(slot_type)
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.offset_left = x_offset
		badge.offset_top = _weakness_label.offset_top + (row_height - WEAKNESS_ICON_SIZE) / 2.0
		badge.offset_right = x_offset + WEAKNESS_ICON_SIZE
		badge.offset_bottom = badge.offset_top + WEAKNESS_ICON_SIZE
		badge.modulate = _weakness_badge_color(slot_type, false)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(badge)
		_weakness_display_nodes.append(badge)
		_combo_badge_labels.append(badge)
		x_offset += WEAKNESS_ICON_SIZE + 8.0

	# Stagger bar along the bottom of the weakness box.
	_stagger_bar = StaggerBar.new()
	_stagger_bar.offset_left = _weakness_bg.offset_left + 6.0
	_stagger_bar.offset_right = _weakness_bg.offset_right - 6.0
	_stagger_bar.offset_bottom = _weakness_bg.offset_bottom - 4.0
	_stagger_bar.offset_top = _stagger_bar.offset_bottom - 6.0
	_stagger_bar.step = stagger_per_combo / float(STAGGER_MAX)
	add_child(_stagger_bar)
	_weakness_display_nodes.append(_stagger_bar)


# Weakness icons: the part's icon colour, dimmed until the combo step is done.
func _weakness_badge_color(slot_type: int, bright: bool) -> Color:
	var c: Color = PartIcons.icon_color(slot_type)
	return c if bright else Color(c.r * 0.35, c.g * 0.35, c.b * 0.35, 1.0)


func _try_advance_weakness_combo() -> void:
	if weakness_combo.is_empty():
		return
	if _combo_progress >= weakness_combo.size():
		return
	if current_card_type == weakness_combo[_combo_progress]:
		_set_badge_bright(_combo_progress)
		_combo_progress += 1
		if _combo_progress == weakness_combo.size():
			Engine.time_scale = 1.0 / AnimationConfig.SLOW_MO_FACTOR
			get_parent().get_node("CombatManager").restore_time_scale_after_delay()
			AudioManager.play_sfx("weakness_combo")
			weakness_combo_triggered.emit()
			await on_weakness_combo_triggered()
	else:
		reset_combo_progress()
		# The card that broke the chain can still start it again (ARM, ARM, LEG vs ARM→LEG).
		if current_card_type == weakness_combo[0]:
			_set_badge_bright(0)
			_combo_progress = 1


func reset_combo_progress() -> void:
	_combo_progress = 0
	for i in range(_combo_badge_labels.size()):
		_combo_badge_labels[i].modulate = _weakness_badge_color(weakness_combo[i], false)


func _set_badge_bright(index: int) -> void:
	_combo_badge_labels[index].modulate = _weakness_badge_color(weakness_combo[index], true)


func is_weakness_combo_complete() -> bool:
	return not weakness_combo.is_empty() and _combo_progress == weakness_combo.size()


# Completing the weakness combo drops the enemy's guard: Exposed for 2 turns (the
# rest of the player's turn and the next one) and stagger_per_combo % of the
# stagger bar. Override to add effects; call super to keep these.
func on_weakness_combo_triggered() -> void:
	add_status(ExposedStatus.new(2))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
	await add_stagger(stagger_per_combo)


# Fills the stagger bar. When it is full the enemy is stunned: it skips its next
# turn and a charge in progress is lost. The bar empties after that turn.
func add_stagger(amount: int) -> void:
	if amount <= 0 or has_status("Stunned"):
		return
	stagger = mini(stagger + amount, STAGGER_MAX)
	_update_stagger_bar()
	if stagger < STAGGER_MAX:
		return
	if _charging:
		float_status_text("INTERRUPTED", EnemyChargedAction.CHARGE_COL)
		set_charge_fx(false)
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
	add_status(StunnedStatus.new())


func _update_stagger_bar() -> void:
	if _stagger_bar:
		_stagger_bar.value = stagger / float(STAGGER_MAX)


func _on_weakness_combo_triggered_chips() -> void:
	if player == null:
		return
	for chip in player.active_chips:
		chip.on_weakness_combo_triggered(player)


# ── Intention display ─────────────────────────────────────────────────────────

func _update_intention_display() -> void:
	if not _intention_label:
		return
	if has_status("Stunned"):
		_intention_label.text = "STUNNED"
		_intention_label.add_theme_color_override("font_color", StunnedStatus.STUN_COL)
		return
	var action = _get_current_action()
	if action == null:
		_intention_label.text = ""
		return
	_intention_label.text = action.get_display_text(self)
	var col: Color = action.get_display_color()
	if _charging and action is EnemyChargedAction and action.action:
		col = action.action.get_display_color()
	_intention_label.add_theme_color_override("font_color", col)


# ── Shield display ────────────────────────────────────────────────────────────

func _update_shield_display() -> void:
	if not enemy_shield_bar:
		return
	enemy_shield_bar.value = enemy_shield
	UI_HELPER.update_bar_label(enemy_shield_label, enemy_shield, enemy_initial_hp, true)


# ── Combat actions ────────────────────────────────────────────────────────────

func perform_action() -> void:
	begin_turn()
	var action = _get_current_action()
	if has_status("Stunned"):
		# Stunned: the turn is skipped and this turn's action is lost (a charge too).
		_charging = false
		set_charge_fx(false)
		_advance_action()
		float_status_text("STUNNED", StunnedStatus.STUN_COL)
		await get_tree().create_timer(AnimationConfig.t(0.9)).timeout
		# The stunned turn is over: the stagger bar starts again.
		stagger = 0
		_update_stagger_bar()
	elif action is EnemyChargedAction and not _charging:
		# Charging turn: the action runs on the next enemy turn.
		_charging = true
		_update_intention_display()
		await action.charge(self)
		set_charge_fx(true)
	else:
		_charging = false
		set_charge_fx(false)
		if action:
			await action.execute(self)
		_advance_action()
	end_turn()
	_update_intention_display()


# ── Charged actions ───────────────────────────────────────────────────────────

func is_charging() -> bool:
	return _charging


# Energy gathering into the enemy while it charges (ChargeAura).
func set_charge_fx(on: bool) -> void:
	if on and not is_instance_valid(_charge_aura):
		_charge_aura = ChargeAura.new()
		_charge_aura.sprite = enemy_sprite
		add_child(_charge_aura)
	elif not on and is_instance_valid(_charge_aura):
		_charge_aura.queue_free()
		_charge_aura = null


# Called by StunnedStatus when the enemy gets stunned.
func on_stunned() -> void:
	_update_intention_display()


# Cancels the action being charged: it never runs and the pattern moves on.
# Called when the player completes the weakness combo during the charging turn.
func interrupt_charge() -> void:
	if not _charging:
		return
	_charging = false
	set_charge_fx(false)
	_advance_action()
	float_status_text("INTERRUPTED", Color(1.0, 0.85, 0.25, 1.0))
	_update_intention_display()


# Start of the enemy's turn: pending statuses start, the shield resets
# (Slay the Spire style, unless something like Fortified keeps it),
# then turn-start statuses (Plating…).
func begin_turn() -> void:
	statuses.activate_pending(self)
	if not statuses.keeps_shield(self):
		enemy_shield = 0
		_update_shield_display()
	statuses.turn_start(self)
	refresh_statuses()


# End of the enemy's turn: statuses count down.
func end_turn() -> void:
	statuses.turn_end(self)
	refresh_statuses()


# ── Statuses (same API as Player) ─────────────────────────────────────────────

# next_turn = true: the status starts at the beginning of the enemy's next turn.
# An enemy acts once per turn, so a buff it gives itself usually goes there.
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


# Damage of an attack whose base is `base`: + Strength, then statuses (Weakened),
# then the player's statuses (Exposed). EnemyAttackAction uses it for the hit and
# for the intention.
func get_attack_damage(base: int) -> int:
	var dmg := modify_attack_damage(base + strength)
	if player != null and is_instance_valid(player):
		dmg = player.modify_incoming_attack_damage(dmg)
	return dmg


# Permanent Strength for this combat (Fury…). Shown in the enemy's status box
# and in its attack intention.
func gain_strength(amount: int) -> void:
	if amount == 0:
		return
	_base_strength += amount
	_refresh_strength_status()
	float_status_text("+%d STRENGTH" % amount, Color(1.0, 0.7, 0.2, 1.0))


# The Strength box shows only the permanent part; Momentum has its own box.
func _refresh_strength_status() -> void:
	var desc := "%+d damage to every attack." % _base_strength
	var s := get_status("Strength")
	if _base_strength == 0:
		if s:
			statuses.remove(self, "Strength")
	elif s:
		s.description = desc
	else:
		statuses.add(self, Status.new("Strength", desc, Color(1.0, 0.7, 0.2, 1.0), -1))
	refresh_statuses()


# Strength given by statuses: Momentum.
func _strength_from_statuses() -> int:
	return get_status_stacks("Momentum")


# Damage of one of this fighter's attacks after its statuses (Weakened: −25 %, rounded down).
func modify_attack_damage(amount: int) -> int:
	return statuses.modify_attack_damage(self, amount)


# Damage of an attack against this enemy after its statuses (Exposed: +50 %, rounded up).
func modify_incoming_attack_damage(amount: int) -> int:
	return statuses.modify_incoming_attack_damage(self, amount)


func refresh_statuses() -> void:
	statuses.render(status_container, status_icons)
	# Momentum changes the attack shown in the intention.
	_update_intention_display()


# The status box sits to the right of the enemy (the player's is to its left).
func _build_status_container() -> void:
	status_container = VBoxContainer.new()
	status_container.name = "StatusContainer"
	status_container.top_level = true
	status_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_container.add_theme_constant_override("separation", 3)
	add_child(status_container)
	status_container.global_position = enemy_original_position + Vector2(100, -104)
	# Status icons: under the health bar, left to right (StatusIcon).
	status_icons = HBoxContainer.new()
	status_icons.name = "StatusIcons"
	status_icons.top_level = true
	status_icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_icons.add_theme_constant_override("separation", 4)
	add_child(status_icons)
	status_icons.global_position = enemy_original_position + Vector2(-86, 56)   # Under the feet, clear of the art.


# Shield from a status or effect, with its visual (Plating…).
func gain_shield(amount: int) -> void:
	if amount <= 0:
		return
	CombatFX.shield_fx(get_parent(), enemy_sprite, amount, Color(0.35, 0.75, 1.0))
	enemy_shield += amount
	_update_shield_display()


# Removes all the enemy's shield (Break).
func break_shield() -> void:
	if enemy_shield <= 0:
		return
	enemy_shield = 0
	_update_shield_display()
	float_status_text("BREAK", Color(1.0, 0.4, 0.6, 1.0))


func float_status_text(text: String, col: Color) -> void:
	CombatFX.float_text(get_parent(), CombatFX.sprite_rect(enemy_sprite).get_center() + Vector2(0, -60), text, col)


func enemy_heal(amount: int) -> void:
	enemy_current_hp = mini(enemy_current_hp + amount, enemy_initial_hp)
	enemy_health_bar.value = enemy_current_hp
	UI_HELPER.update_bar_label(enemy_health_label, enemy_current_hp, enemy_initial_hp)


# ── Combo display ─────────────────────────────────────────────────────────────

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


# ── Health ────────────────────────────────────────────────────────────────────

func _process(_delta: float) -> void:
	pass


func set_enemy_initial_health():
	enemy_current_hp = enemy_initial_hp
	enemy_health_bar.max_value = enemy_initial_hp
	enemy_health_bar.value = enemy_current_hp
	UI_HELPER.update_bar_label(enemy_health_label, enemy_current_hp, enemy_initial_hp)
	UI_HELPER.style_bar(enemy_health_bar, Color(0.85, 0.18, 0.25))
	UI_HELPER.style_bar_label(enemy_health_label)


func set_enemy_initial_shield() -> void:
	enemy_shield = 0
	enemy_shield_bar.max_value = enemy_initial_hp
	enemy_shield_bar.value = 0
	UI_HELPER.update_bar_label(enemy_shield_label, 0, enemy_initial_hp, true)

	UI_HELPER.style_bar(enemy_shield_bar, Color(0.25, 0.65, 1.0), true)
	UI_HELPER.style_bar_label(enemy_shield_label)


func enemy_take_damage(amount: int, shake_speed: float = 0.05) -> void:
	# The first hit of each card execution is "the attack": Evade can cancel the
	# whole execution and Thorns hits back once.
	if not damage_dealt_this_card:
		damage_dealt_this_card = true
		_evading_this_card = not statuses.process_incoming_attack(self, player)
		if not _evading_this_card:
			_try_advance_weakness_combo()
	if _evading_this_card:
		await enemy_shake_animation(shake_speed)
		return
	AudioManager.play_sfx("enemy_hurt")
	# Count every hit toward the combo meter before shield absorbs it.
	combo_count += amount
	update_combo_display()
	# Shield absorbs damage first.
	if enemy_shield > 0:
		var absorbed := mini(amount, enemy_shield)
		enemy_shield -= absorbed
		amount -= absorbed
		_update_shield_display()

	if amount > 0:
		_lose_hp(amount)

	flash_damage()
	await enemy_shake_animation(shake_speed)


# Damage from a status (player's Thorns…). The shield absorbs it, but it is not
# an attack: no combo meter, no weakness combo, no Evade.
func take_status_damage(amount: int) -> void:
	if amount <= 0:
		return
	AudioManager.play_sfx("enemy_hurt")
	if enemy_shield > 0:
		var absorbed := mini(amount, enemy_shield)
		enemy_shield -= absorbed
		amount -= absorbed
		_update_shield_display()
	if amount > 0:
		_lose_hp(amount)
	# Only a flash: shaking would kill `tween`, which may be the enemy's own
	# attack animation (Thorns hits back in the middle of it).
	flash_damage()


func _lose_hp(amount: int) -> void:
	enemy_current_hp = clamp(enemy_current_hp - amount, 0, enemy_initial_hp)
	enemy_health_bar.value = enemy_current_hp
	UI_HELPER.update_bar_label(enemy_health_label, enemy_current_hp, enemy_initial_hp)

	if enemy_current_hp == 0 and not pending_death:
		pending_death = true
		# Knockout: ring the boxing bell right on the killing blow.
		AudioManager.play_sfx("boxing_bell")
		AudioManager.play_sfx("enemy_death")
		Engine.time_scale = 1.0 / AnimationConfig.SLOW_MO_FACTOR
		get_parent().get_node("CombatManager").restore_time_scale_after_delay()


func enemy_shake_animation(shake_speed: float = 0.05) -> void:
	if tween and tween.is_running():
		tween.kill()

	tween = create_tween()

	var shake_strength: float = 10.0

	tween.tween_property(self, "position:x", enemy_original_position.x + shake_strength, AnimationConfig.t(shake_speed))
	tween.tween_property(self, "position:x", enemy_original_position.x - shake_strength, AnimationConfig.t(shake_speed))
	tween.tween_property(self, "position:x", enemy_original_position.x + shake_strength / 2, AnimationConfig.t(shake_speed))
	tween.tween_property(self, "position", enemy_original_position, AnimationConfig.t(shake_speed))

	await tween.finished


func flash_damage():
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
	tween.set_parallel(true)

	tween.tween_property(enemy_sprite, "modulate:a", 0.0, duration)

	if enemy_health_bar:
		tween.tween_property(enemy_health_bar, "modulate:a", 0.0, duration)
	if enemy_health_label:
		tween.tween_property(enemy_health_label, "modulate:a", 0.0, duration)
	if _intention_bg:
		tween.tween_property(_intention_bg, "modulate:a", 0.0, duration)
	if _intention_label:
		tween.tween_property(_intention_label, "modulate:a", 0.0, duration)
	if _name_label:
		tween.tween_property(_name_label, "modulate:a", 0.0, duration)
	if enemy_shield_bar:
		tween.tween_property(enemy_shield_bar, "modulate:a", 0.0, duration)
	for node in _weakness_display_nodes:
		tween.tween_property(node, "modulate:a", 0.0, duration)
	if status_container:
		tween.tween_property(status_container, "modulate:a", 0.0, duration)
	if status_icons:
		tween.parallel().tween_property(status_icons, "modulate:a", 0.0, duration)

	tween.tween_property(self, "position:y", 20.0, duration).as_relative()

	await tween.finished
	queue_free()


func enemy_generic_attack_animation(damage_to_deal: int = -1) -> void:
	if damage_to_deal < 0:
		damage_to_deal = enemy_attack

	if tween and tween.is_running():
		tween.kill()

	AudioManager.play_sfx("enemy_attack")
	tween = create_tween()
	var attack_distance := -100.0
	var attack_speed := 0.12
	var impact_speed := 0.06
	var shake_strength := 10.0
	var tilt_angle := deg_to_rad(-8)

	tween.tween_property(self, "position:x", enemy_original_position.x + attack_distance, AnimationConfig.t(attack_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	tween.tween_property(self, "rotation", tilt_angle, AnimationConfig.t(impact_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	tween.tween_callback(func():
		if player:
			var pr := CombatFX.sprite_rect(player.player_sprite)
			var hit_at := pr.get_center() + Vector2(randf_range(0, pr.size.x * 0.3), randf_range(-pr.size.y * 0.2, pr.size.y * 0.1))
			CombatFX.impact(get_parent(), hit_at, CombatFX.ENEMY_HIT_COL, 1.2)
			# Evade and Thorns on the player react here.
			player.receive_attack(damage_to_deal, self)
	)

	tween.tween_property(self, "position:x", -shake_strength, AnimationConfig.t(impact_speed)).as_relative() \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:x", shake_strength * 2, AnimationConfig.t(impact_speed)).as_relative() \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:x", -shake_strength, AnimationConfig.t(impact_speed)).as_relative() \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "rotation", 0.0, AnimationConfig.t(impact_speed)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	tween.tween_property(self, "position:x", enemy_original_position.x, AnimationConfig.t(attack_speed * 1.5)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	await tween.finished


func _on_do_enemy_damage_button_pressed() -> void:
	enemy_take_damage(3)


func _on_enemy_attack_animation_button_pressed() -> void:
	enemy_generic_attack_animation()
