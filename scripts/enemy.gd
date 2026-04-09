extends Node2D
class_name Enemy

enum Intention { ATTACK, DEFEND }

#Enemy logic values
var enemy_name: String = "Enemigo genérico"
var enemy_initial_hp: int = 10
var enemy_current_hp: int
var enemy_attack: int = 12
var enemy_defend: int = 8
var enemy_shield: int = 0
var current_intention: Intention = Intention.ATTACK
var pending_death: bool = false
var weakness_combo: Array[Types.CardSlotType] = []
var _weakness_display_nodes: Array[Node] = []
var _combo_badge_labels: Array[Label] = []
var _combo_progress: int = 0
var damage_dealt_this_card: bool = false
var current_card_type: Types.CardSlotType = Types.CardSlotType.NOTHING

#Enemy animation parameters
var enemy_original_position: Vector2
var tween: Tween
var flash_tween: Tween

#Combo display
var combo_count: int = 0
var combo_tween: Tween
@onready var combo_label: Label = $ComboLabel

# Intention display — built programmatically in _ready
var _intention_label: Label

@onready var enemy_health_bar: ProgressBar = $EnemyProgressBar
@onready var enemy_health_label: Label = $EnemyProgressBar/EnemyHealthLabel
@onready var enemy_shield_bar: ProgressBar = $EnemyShieldBar
@onready var enemy_shield_label: Label = $EnemyShieldBar/EnemyShieldLabel
const UI_HELPER := preload("res://scripts/utils/ui_helper.gd")
@onready var player: Player
@onready var enemy_sprite: Sprite2D = $EnemySprite

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	enemy_original_position = global_position
	player = get_parent().get_node("Player")
	set_enemy_initial_health()
	set_enemy_initial_shield()
	_build_intention_display()
	_update_intention_display()
	_build_weakness_display()


func _build_intention_display() -> void:
	var intention_bg := ColorRect.new()
	intention_bg.color = Color(0.06, 0.06, 0.10, 0.88)
	intention_bg.position = Vector2(-55, -172)
	intention_bg.size = Vector2(110, 22)
	intention_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(intention_bg)

	_intention_label = Label.new()
	_intention_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intention_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_intention_label.position = Vector2(-55, -172)
	_intention_label.size = Vector2(110, 22)
	_intention_label.add_theme_font_size_override("font_size", 12)
	_intention_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_intention_label)


func _build_weakness_display() -> void:
	if weakness_combo.is_empty():
		return

	var type_colors: Dictionary = {
		Types.CardSlotType.ARM:      Color(1.0, 0.6, 0.1, 1.0),
		Types.CardSlotType.LEG:      Color(0.4, 0.95, 0.8, 1.0),
		Types.CardSlotType.HEAD:     Color(0.2, 0.4, 0.9, 1.0),
		Types.CardSlotType.ACCESORY: Color(1.0, 0.2, 0.2, 1.0),
	}

	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.10, 0.88)
	bg.position = Vector2(-75, -198)
	bg.size = Vector2(150, 22)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_weakness_display_nodes.append(bg)

	var weak_label := Label.new()
	weak_label.text = "WEAK:"
	weak_label.position = Vector2(-73, -198)
	weak_label.size = Vector2(40, 22)
	weak_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	weak_label.add_theme_font_size_override("font_size", 10)
	weak_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85, 1.0))
	weak_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(weak_label)
	_weakness_display_nodes.append(weak_label)

	var x_offset: float = -73.0 + 38.0
	for slot_type in weakness_combo:
		var type_name: String = Types.CardSlotType.keys()[slot_type]
		var full_color: Color = type_colors.get(slot_type, Color(1, 1, 1, 1))
		var dim_color := Color(full_color.r * 0.35, full_color.g * 0.35, full_color.b * 0.35, 1.0)
		var badge := Label.new()
		badge.text = type_name
		badge.position = Vector2(x_offset, -198)
		badge.size = Vector2(36, 22)
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 10)
		badge.add_theme_color_override("font_color", dim_color)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(badge)
		_weakness_display_nodes.append(badge)
		_combo_badge_labels.append(badge)
		x_offset += 36.0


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
			await on_weakness_combo_triggered()
	else:
		reset_combo_progress()


func reset_combo_progress() -> void:
	_combo_progress = 0
	var type_colors: Dictionary = {
		Types.CardSlotType.ARM:      Color(1.0, 0.6, 0.1, 1.0),
		Types.CardSlotType.LEG:      Color(0.4, 0.95, 0.8, 1.0),
		Types.CardSlotType.HEAD:     Color(0.2, 0.4, 0.9, 1.0),
		Types.CardSlotType.ACCESORY: Color(1.0, 0.2, 0.2, 1.0),
	}
	for i in range(_combo_badge_labels.size()):
		var full_color: Color = type_colors.get(weakness_combo[i], Color(1, 1, 1, 1))
		var dim_color := Color(full_color.r * 0.35, full_color.g * 0.35, full_color.b * 0.35, 1.0)
		_combo_badge_labels[i].add_theme_color_override("font_color", dim_color)


func _set_badge_bright(index: int) -> void:
	var type_colors: Dictionary = {
		Types.CardSlotType.ARM:      Color(1.0, 0.6, 0.1, 1.0),
		Types.CardSlotType.LEG:      Color(0.4, 0.95, 0.8, 1.0),
		Types.CardSlotType.HEAD:     Color(0.2, 0.4, 0.9, 1.0),
		Types.CardSlotType.ACCESORY: Color(1.0, 0.2, 0.2, 1.0),
	}
	var full_color: Color = type_colors.get(weakness_combo[index], Color(1, 1, 1, 1))
	_combo_badge_labels[index].add_theme_color_override("font_color", full_color)


func is_weakness_combo_complete() -> bool:
	return not weakness_combo.is_empty() and _combo_progress == weakness_combo.size()


func on_weakness_combo_triggered() -> void:
	await get_tree().process_frame


func _update_intention_display() -> void:
	if not _intention_label:
		return
	match current_intention:
		Intention.ATTACK:
			_intention_label.text = "ATTACK  %d" % enemy_attack
			_intention_label.add_theme_color_override("font_color", Color(0.95, 0.35, 0.25, 1.0))
		Intention.DEFEND:
			_intention_label.text = "DEFEND  %d" % enemy_defend
			_intention_label.add_theme_color_override("font_color", Color(0.35, 0.75, 1.0, 1.0))


func _update_shield_display() -> void:
	if not enemy_shield_bar:
		return
	enemy_shield_bar.value = enemy_shield
	UI_HELPER.update_bar_label(enemy_shield_label, enemy_shield, enemy_initial_hp, true)


# Called each enemy turn. Override in subclasses to set the next intention.
func advance_intention() -> void:
	pass


func perform_action() -> void:
	# Shield resets at the start of each enemy action (Slay the Spire style).
	enemy_shield = 0
	_update_shield_display()
	match current_intention:
		Intention.ATTACK:
			await perform_attack()
		Intention.DEFEND:
			await perform_defend()
	advance_intention()
	_update_intention_display()


func perform_attack() -> void:
	await enemy_generic_attack_animation()


func perform_defend() -> void:
	enemy_shield += enemy_defend
	_update_shield_display()
	var t := create_tween()
	t.tween_property(enemy_sprite, "modulate", Color(0.4, 0.75, 1.0, 1.0), AnimationConfig.t(0.12))
	t.tween_property(enemy_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), AnimationConfig.t(0.22))
	await t.finished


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


func set_enemy_initial_shield() -> void:
	enemy_shield = 0
	enemy_shield_bar.max_value = enemy_initial_hp
	enemy_shield_bar.value = 0
	UI_HELPER.update_bar_label(enemy_shield_label, 0, enemy_initial_hp, true)

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0, 0, 0, 0)
	enemy_shield_bar.add_theme_stylebox_override("background", bg_style)

	var fill_style2 := StyleBoxFlat.new()
	fill_style2.bg_color = Color(0.3, 0.7, 1.0)
	enemy_shield_bar.add_theme_stylebox_override("fill", fill_style2)


func enemy_take_damage(amount: int, shake_speed: float = 0.05) -> void:
	if not damage_dealt_this_card:
		_try_advance_weakness_combo()
	damage_dealt_this_card = true
	# Shield absorbs damage first.
	if enemy_shield > 0:
		var absorbed := mini(amount, enemy_shield)
		enemy_shield -= absorbed
		amount -= absorbed
		_update_shield_display()

	if amount > 0:
		combo_count += amount
		update_combo_display()
		enemy_current_hp = clamp(enemy_current_hp - amount, 0, enemy_initial_hp)
		enemy_health_bar.value = enemy_current_hp
		UI_HELPER.update_bar_label(enemy_health_label, enemy_current_hp, enemy_initial_hp)

		# Trigger slow-mo immediately on killing blow.
		if enemy_current_hp == 0 and not pending_death:
			pending_death = true
			Engine.time_scale = 1.0 / AnimationConfig.SLOW_MO_FACTOR
			get_parent().get_node("CombatManager").restore_time_scale_after_delay()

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
	if _intention_label:
		tween.tween_property(_intention_label, "modulate:a", 0.0, duration)
	if enemy_shield_bar:
		tween.tween_property(enemy_shield_bar, "modulate:a", 0.0, duration)
	for node in _weakness_display_nodes:
		tween.tween_property(node, "modulate:a", 0.0, duration)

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
