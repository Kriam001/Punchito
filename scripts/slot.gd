extends Node2D
class_name Slot

var command_card: Card = null
var slot_type: Types.CardSlotType = Types.CardSlotType.NOTHING
var upgrades: Array = [] # List of SlotUpgrade enum ints identifying current slot upgrades/buffs
var slot_tween: Tween = null
var burn_amount: int = 0
var was_used_this_turn: bool = false


@onready var slot_root: Node2D = $SlotRoot
@onready var slot_type_label: Label = $SlotRoot/SlotTypeLabel
@onready var slot_background: ColorRect = $SlotRoot/SlotBackground
@onready var slot_background2: ColorRect = $SlotRoot/SlotBackground2
@onready var upgrades_container: VBoxContainer = $SlotRoot/UpgradesContainer
@onready var cross_overlay: Label = $SlotRoot/CrossOverlay

var is_crossed: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_slot_display()

	# Ensure upgrades UI reflects current (initially empty) state
	update_upgrades_display()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	

func update_slot_display() -> void:
	slot_type_label.text = Types.CardSlotType.keys()[slot_type]

	# Set colors according to slot type so cards and slots share a palette
	var main_color: Color
	match slot_type:
		Types.CardSlotType.ARM:
			main_color = Color(1.0, 0.6, 0.1, 1.0) # Orange
		Types.CardSlotType.LEG:
			main_color = Color(0.4, 0.95, 0.8, 1.0) # Light green/teal
		Types.CardSlotType.HEAD:
			main_color = Color(0.2, 0.4, 0.9, 1.0) # Darker blue
		Types.CardSlotType.ACCESORY:
			main_color = Color(1.0, 0.2, 0.2, 1.0) # Red
		Types.CardSlotType.NOTHING:
			main_color = Color(0.7, 0.7, 0.7, 1.0) # Gray
		_:
			main_color = Color(1, 1, 1, 1)

	# Dark variants matching the card dark theme.
	var dark_variant := Color(lerp(main_color.r, 0.0, 0.6), lerp(main_color.g, 0.0, 0.6), lerp(main_color.b, 0.0, 0.6), main_color.a)
	var light_variant := Color(lerp(main_color.r, 0.0, 0.35), lerp(main_color.g, 0.0, 0.35), lerp(main_color.b, 0.0, 0.35), main_color.a)

	# Apply colors if nodes exist
	if slot_background:
		slot_background.color = dark_variant
	if slot_background2:
		slot_background2.color = light_variant

	# White text against dark backgrounds.
	if slot_type_label:
		slot_type_label.modulate = Color(1, 1, 1, 1)
		slot_type_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))


func update_upgrades_display() -> void:
	# Clear existing UI children
	for child in upgrades_container.get_children():
		child.queue_free()

	# Add a label per upgrade (simple textual badges)
	for upg in upgrades:
		# upg is an int from Types.SlotUpgrade
		var center := CenterContainer.new()
		var label := Label.new()
		var text := ""
		var color := Color(1, 1, 1)
		match upg:
			Types.SlotUpgrade.POWERED:
				text = "Powered"
				color = Color(0.6, 1.0, 0.6)
			Types.SlotUpgrade.BURNED:
				text = "Burning x%d" % burn_amount
				color = Color(1.0, 0.6, 0.4)
			_:
				text = str(upg)
		label.text = text
		label.modulate = color
		center.add_child(label)
		upgrades_container.add_child(center)


func add_upgrade(upgrade: int) -> void:
	# Adds an upgrade (enum int) to this slot and updates the UI
	upgrades.append(upgrade)
	update_upgrades_display()
	# Play a small pulse to indicate the slot received an upgrade
	await play_pulse_animation()


func play_pulse_animation() -> void:
	# Small scale + color pulse similar to card pulse
	if slot_tween and slot_tween.is_running():
		slot_tween.kill()

	slot_tween = create_tween()
	slot_tween.set_trans(Tween.TRANS_SINE)
	slot_tween.set_ease(Tween.EASE_IN_OUT)


	# Slight brighten applied to the SlotRoot so the whole slot pulses
	var original_modulate := slot_root.modulate
	var bright := Color(original_modulate.r * 1.1, original_modulate.g * 1.1, original_modulate.b * 1.1, original_modulate.a)

	# Small scale pulse on the SlotRoot
	var original_scale := slot_root.scale
	slot_tween.tween_property(slot_root, "modulate", bright, 0.1)
	slot_tween.tween_property(slot_root, "scale", original_scale * 1.1, 0.1)

	slot_tween.tween_property(slot_root, "modulate", original_modulate, 0.1)
	slot_tween.tween_property(slot_root, "scale", original_scale, 0.1)

	await slot_tween.finished


func remove_upgrade(upgrade: int) -> bool:
	# Removes the first matching upgrade (enum int). Returns true if removed.
	for i in range(upgrades.size()):
		if upgrades[i] == upgrade:
			upgrades.remove_at(i)
			update_upgrades_display()
			return true
	return false


func clear_upgrades() -> void:
	upgrades.clear()
	update_upgrades_display()


func has_upgrade(upgrade: int) -> bool:
	return upgrade in upgrades
	

func get_slot_size() -> Vector2:
	return slot_background.size


func get_slot_position() -> Vector2:
	return slot_root.global_position


func apply_burn(amount: int) -> void:
	burn_amount += amount
	if not has_upgrade(Types.SlotUpgrade.BURNED):
		upgrades.append(Types.SlotUpgrade.BURNED)
	update_upgrades_display()
	await play_pulse_animation()


func play_burn_animation() -> void:
	if slot_tween and slot_tween.is_running():
		slot_tween.kill()
	slot_tween = create_tween()
	var original_modulate := slot_root.modulate
	slot_tween.tween_property(slot_root, "modulate", Color(2.0, 0.7, 0.1, 1.0), 0.1)
	slot_tween.tween_property(slot_root, "modulate", original_modulate, 0.25)
	await slot_tween.finished


func set_crossed(crossed: bool) -> void:
	is_crossed = crossed
	cross_overlay.visible = crossed


func get_command_card() -> Card:
	if command_card:
		return command_card
	else:
		return null
