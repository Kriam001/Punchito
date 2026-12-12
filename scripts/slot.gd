extends Node2D
class_name Slot

const PulseConfig = preload("res://scripts/animations/PulseConfig.gd")

var command_card: Card = null
var slot_type: Types.CardSlotType = Types.CardSlotType.NOTHING
var upgrades: Array = [] # List of SlotUpgrade enum ints identifying current slot upgrades/buffs
var slot_tween: Tween = null
var burn_amount: int = 0
var disabled_turns: int = 0  # 0 = permanent, >0 = turns remaining
# Rewired (Slot.apply_rewire): the slot shows and acts as another type for a few
# player turns, then goes back to original_slot_type.
var rewired_turns: int = 0
var original_slot_type: Types.CardSlotType = Types.CardSlotType.NOTHING
var was_used_this_turn: bool = false

# Chip port state
var equipped_chip: SlotChip = null
var port_count: int = 1

@onready var slot_root: Node2D = $SlotRoot
@onready var slot_type_label: Label = $SlotRoot/SlotTypeLabel
@onready var slot_background: ColorRect = $SlotRoot/SlotBackground
@onready var slot_background2: ColorRect = $SlotRoot/SlotBackground2
@onready var upgrades_container: VBoxContainer = $SlotRoot/UpgradesContainer
@onready var cross_overlay: Label = $SlotRoot/CrossOverlay

var is_crossed: bool = false

# Big body part icon (PartIcons) shown as a watermark in the slot. NOTHING shows none.
var _type_icon: TextureRect = null
const TYPE_ICON_SIZE := 116.0

# Chip port UI nodes (built in _ready)
var _chip_ports_header: Panel = null
var _chip_ports_header_style: StyleBoxFlat = null
var _chip_ports_row: HBoxContainer = null
var _chip_tooltip: PanelContainer = null
var _chip_tooltip_title: Label = null
var _chip_tooltip_desc: RichTextLabel = null
var _chip_tooltip_keyword_boxes: HBoxContainer = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_slot_display()
	update_upgrades_display()
	_build_chip_ports_ui()
	_build_chip_tooltip_ui()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func update_slot_display() -> void:
	slot_type_label.text = ""   # The part is shown as an icon (_type_icon), never in letters.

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

	# The ColorRects only define size/position now; a rounded "socket" panel is drawn instead.
	if slot_background:
		slot_background.color = Color(0, 0, 0, 0)
	if slot_background2:
		slot_background2.color = Color(0, 0, 0, 0)
	_update_slot_frame(main_color, dark_variant, light_variant)

	# Part icon shown as a faint watermark (cards placed on top cover it).
	if slot_type_label:
		slot_type_label.modulate = Color(1, 1, 1, 1)
		_update_type_icon()

	# Update chip ports header color to match slot type if it exists
	if _chip_ports_header:
		var header_color := Color(
			lerp(main_color.r, 0.0, 0.75),
			lerp(main_color.g, 0.0, 0.75),
			lerp(main_color.b, 0.0, 0.75),
			1.0
		)
		_chip_ports_header_style.bg_color = header_color
		_chip_ports_header_style.border_color = Color(main_color, 0.45)


var _slot_frame_style: StyleBoxFlat = null
var _slot_inner_style: StyleBoxFlat = null


func _update_type_icon() -> void:
	if _type_icon == null:
		_type_icon = TextureRect.new()
		_type_icon.name = "SlotTypeIcon"
		_type_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_type_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_type_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_type_icon.size = Vector2(TYPE_ICON_SIZE, TYPE_ICON_SIZE)
		slot_type_label.add_child(_type_icon)
	_type_icon.position = (slot_type_label.size - _type_icon.size) / 2.0
	_type_icon.texture = PartIcons.texture(slot_type)   # null for NOTHING: empty slot.
	_type_icon.modulate = Color(PartIcons.icon_color(slot_type), 0.45)


func _update_slot_frame(main_color: Color, dark_variant: Color, light_variant: Color) -> void:
	if _slot_frame_style == null:
		_slot_frame_style = StyleBoxFlat.new()
		_slot_frame_style.set_corner_radius_all(14)
		_slot_frame_style.set_border_width_all(3)
		_slot_frame_style.anti_aliasing = true
		_slot_frame_style.shadow_size = 8
		var frame := Panel.new()
		frame.name = "SlotFrame"
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.offset_left = slot_background.offset_left
		frame.offset_top = slot_background.offset_top
		frame.offset_right = slot_background.offset_right
		frame.offset_bottom = slot_background.offset_bottom
		frame.add_theme_stylebox_override("panel", _slot_frame_style)
		slot_root.add_child(frame)
		slot_root.move_child(frame, 0)

		# Inner recessed area where the card sits.
		_slot_inner_style = StyleBoxFlat.new()
		_slot_inner_style.set_corner_radius_all(10)
		_slot_inner_style.set_border_width_all(1)
		_slot_inner_style.anti_aliasing = true
		var inner := Panel.new()
		inner.name = "SlotInner"
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.offset_left = slot_background2.offset_left
		inner.offset_top = slot_background2.offset_top
		inner.offset_right = slot_background2.offset_right
		inner.offset_bottom = slot_background2.offset_bottom
		inner.add_theme_stylebox_override("panel", _slot_inner_style)
		slot_root.add_child(inner)
		slot_root.move_child(inner, 1)

	_slot_frame_style.bg_color = Color(dark_variant.darkened(0.3), 0.92)
	_slot_frame_style.border_color = light_variant.lerp(main_color, 0.5)
	_slot_frame_style.shadow_color = Color(main_color, 0.18)
	_slot_inner_style.bg_color = Color(0.02, 0.025, 0.04, 0.75)
	_slot_inner_style.border_color = Color(main_color, 0.25)


const _STATUS_SHADER := preload("res://shaders/slot_status.gdshader")
const _FX_MARGIN := 26.0
const _SLOT_SIZE := Vector2(208.0, 256.0)
const _BURN_COLOR := Color(1.0, 0.5, 0.12)
const _POWER_COLOR := Color(0.65, 0.4, 1.0)
const _LOCK_COLOR := Color(1.0, 0.35, 0.35)
const _REWIRE_COLOR := Color(0.3, 1.0, 0.85)

var _fx_burn: ColorRect = null
var _fx_power: ColorRect = null
var _fx_lock: ColorRect = null
var _lock_glyph: StatusGlyph = null
var _lock_turns: Label = null
var _badges: HBoxContainer = null


# Shows the slot's status effects over the whole slot (also over a card placed in it):
#   Burning   -> the slot is on fire; badge with the burn amount.
#   Empowered -> electric arcs crawl around the frame; badge with a bolt.
#   Disabled  -> the slot is shut with hazard stripes and a padlock (and turns left).
#   Rewired   -> the slot shows its new type; badge with a loop arrow and turns left.
func update_upgrades_display() -> void:
	for child in upgrades_container.get_children():
		child.queue_free()
	_ensure_status_nodes()

	var burning := has_upgrade(Types.SlotUpgrade.BURNED)
	var powered := has_upgrade(Types.SlotUpgrade.POWERED)
	var locked := has_upgrade(Types.SlotUpgrade.DISABLED)
	_fx_burn.visible = burning
	(_fx_burn.material as ShaderMaterial).set_shader_parameter("strength", clampf(0.8 + burn_amount * 0.12, 0.8, 1.6))
	_fx_power.visible = powered
	_fx_lock.visible = locked
	_lock_glyph.visible = locked
	_lock_turns.visible = false   # The turns left are shown in the lock badge, under the ports.
	_lock_turns.text = "%d turn%s" % [disabled_turns, "" if disabled_turns == 1 else "s"]

	for child in _badges.get_children():
		child.queue_free()
	if burning:
		_badges.add_child(_make_badge("flame", "x%d" % burn_amount, _BURN_COLOR,
			"Burned x%d" % burn_amount,
			"At the start of your turn, you take %d damage. It clears at the end of the turn if no card was executed here." % burn_amount))
	if powered:
		var stacks := upgrades.count(Types.SlotUpgrade.POWERED)
		_badges.add_child(_make_badge("bolt", "x%d" % stacks if stacks > 1 else "", _POWER_COLOR,
			"Powered",
			"The card executed here triggers one more time. Used up when that card runs."))
	if has_upgrade(Types.SlotUpgrade.REWIRED):
		_badges.add_child(_make_badge("rewire", "%d" % rewired_turns, _REWIRE_COLOR,
			"Rewired (%d)" % rewired_turns,
			"This slot counts as a %s slot for %d more turn%s, so that part gets the slot bonus. Then it goes back to %s." % [
				PartIcons.token(slot_type), rewired_turns, "" if rewired_turns == 1 else "s",
				PartIcons.token(original_slot_type) if original_slot_type != Types.CardSlotType.NOTHING else "an empty slot"]))
	if locked:
		var lock_desc := "No card can be placed here for %d more turn%s." % [disabled_turns, "" if disabled_turns == 1 else "s"] \
			if disabled_turns > 0 else "No card can be placed here."
		_badges.add_child(_make_badge("lock", "%d" % disabled_turns if disabled_turns > 0 else "", _LOCK_COLOR,
			"Disabled (%d)" % disabled_turns if disabled_turns > 0 else "Disabled", lock_desc))

	# The red X is only for "you can't drop a card here" while dragging; the padlock covers Disabled.
	cross_overlay.visible = is_crossed


func _ensure_status_nodes() -> void:
	if _fx_burn:
		return
	_fx_burn = _make_status_fx(0)
	_fx_power = _make_status_fx(1)
	_fx_lock = _make_status_fx(2)

	_lock_glyph = StatusGlyph.new()
	_lock_glyph.kind = "lock"
	_lock_glyph.color = _LOCK_COLOR
	_lock_glyph.position = Vector2(-50, -60)
	_lock_glyph.size = Vector2(100, 100)
	_lock_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lock_glyph.z_index = 91
	slot_root.add_child(_lock_glyph)

	_lock_turns = Label.new()
	_lock_turns.position = Vector2(-50, 42)
	_lock_turns.size = Vector2(100, 30)
	_lock_turns.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_turns.add_theme_font_size_override("font_size", 20)
	_lock_turns.add_theme_color_override("font_color", Color(1.0, 0.85, 0.8))
	_lock_turns.add_theme_constant_override("outline_size", 5)
	_lock_turns.add_theme_color_override("font_outline_color", Color(0.15, 0.0, 0.0))
	_lock_turns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lock_turns.z_index = 91
	slot_root.add_child(_lock_turns)

	_badges = HBoxContainer.new()
	_badges.alignment = BoxContainer.ALIGNMENT_CENTER
	_badges.add_theme_constant_override("separation", 6)
	_badges.offset_left = -104.0
	_badges.offset_right = 104.0
	# Under the chip port strip: slot, then its ports, then its statuses.
	_badges.offset_top = 128.0 + _PORT_STRIP_GAP + _PORT_STRIP_H + 3.0
	_badges.offset_bottom = _badges.offset_top + _BADGE_ROW_H
	_badges.mouse_filter = Control.MOUSE_FILTER_PASS   # badges show a tooltip on hover
	_badges.z_index = 112
	slot_root.add_child(_badges)


func _make_status_fx(mode: int) -> ColorRect:
	var fx := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = _STATUS_SHADER
	mat.set_shader_parameter("mode", mode)
	# The effect wraps the slot AND its chip port strip, so it frames them from outside.
	var fx_rect := _SLOT_SIZE + Vector2(0.0, _PORT_STRIP_GAP + _PORT_STRIP_H)
	mat.set_shader_parameter("rect_size", fx_rect)
	mat.set_shader_parameter("margin", _FX_MARGIN)
	fx.material = mat
	fx.position = -_SLOT_SIZE / 2.0 - Vector2(_FX_MARGIN, _FX_MARGIN)
	fx.size = fx_rect + Vector2(_FX_MARGIN, _FX_MARGIN) * 2.0
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.z_index = 90   # Under a card placed in the slot (cards use z_index 100): the card lies on top of the slot.
	fx.visible = false
	slot_root.add_child(fx)
	return fx


# A slot status badge. Hovering it shows a tooltip with what the status does.
func _make_badge(kind: String, text: String, col: Color, title := "", desc := "") -> PanelContainer:
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if title != "":
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.mouse_entered.connect(_show_badge_tooltip.bind(badge, title, desc, col))
		badge.mouse_exited.connect(_hide_badge_tooltip)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.04, 0.07, 0.95)
	style.border_color = col
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(col, 0.5)
	style.shadow_size = 5
	style.content_margin_left = 6
	style.content_margin_right = 8 if text != "" else 6
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	style.anti_aliasing = true
	badge.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(row)
	var glyph := StatusGlyph.new()
	glyph.kind = kind
	glyph.color = col
	glyph.custom_minimum_size = Vector2(20, 20)
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(glyph)
	if text != "":
		var lbl := Label.new()
		lbl.text = text
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.5))
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)
	return badge


var _badge_tooltip: PanelContainer = null

# Tooltip of a slot status badge, above the badge row (over the slot's bottom),
# in the same style as the keyword and status panels.
func _show_badge_tooltip(badge: Control, title: String, desc: String, col: Color) -> void:
	_hide_badge_tooltip()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.keyword_style(col))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 500
	panel.z_as_relative = false
	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 6)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 3)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 1)
	margin.add_child(vbox)
	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.add_theme_color_override("font_color", col)
	title_lbl.add_theme_font_size_override("font_size", UIConfig.STATUS_TITLE_FONT_SIZE)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title_lbl)
	var desc_lbl := RichTextLabel.new()
	desc_lbl.bbcode_enabled = true
	desc_lbl.fit_content = true
	desc_lbl.scroll_active = false
	desc_lbl.custom_minimum_size = Vector2(170.0, 0.0)
	desc_lbl.add_theme_font_size_override("normal_font_size", UIConfig.STATUS_DESC_FONT_SIZE)
	desc_lbl.text = Keywords.apply_to_text(desc)   # {ARM}… become their icons
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(desc_lbl)
	slot_root.add_child(panel)
	_badge_tooltip = panel
	_place_badge_tooltip.call_deferred(badge)


func _place_badge_tooltip(badge: Control) -> void:
	if _badge_tooltip == null or not is_instance_valid(badge):
		return
	_badge_tooltip.reset_size()
	var sz := _badge_tooltip.get_combined_minimum_size()
	var bx := badge.position.x + _badges.offset_left + badge.size.x / 2.0
	_badge_tooltip.position = Vector2(bx - sz.x / 2.0, _badges.offset_top - sz.y - 4.0)


func _hide_badge_tooltip() -> void:
	if _badge_tooltip and is_instance_valid(_badge_tooltip):
		_badge_tooltip.queue_free()
	_badge_tooltip = null


# Small neon symbol for slot statuses (flame, bolt, padlock).
class StatusGlyph extends Control:
	var kind: String = "flame"
	var color: Color = Color.WHITE

	func _draw() -> void:
		var s := minf(size.x, size.y) / 70.0
		var xf := Transform2D(0.0, Vector2(s, s), 0.0, size / 2.0)
		match kind:
			"flame": IconPainter.flame(self, xf, color)
			"bolt": IconPainter.bolt(self, xf, color)
			"lock": IconPainter.padlock(self, xf * IconPainter.T(Vector2(0, -6)), color)
			"rewire": IconPainter.circular_arrow(self, xf * IconPainter.T(Vector2.ZERO, 1.1), color)
		IconPainter.reset(self)


func add_upgrade(upgrade: int) -> void:
	# Adds an upgrade (enum int) to this slot and updates the UI
	upgrades.append(upgrade)
	update_upgrades_display()
	if upgrade == Types.SlotUpgrade.POWERED:
		AudioManager.play_sfx("empower")
	# Play a small pulse to indicate the slot received an upgrade
	await play_pulse_animation()


func play_pulse_animation() -> void:
	if slot_tween and slot_tween.is_running():
		slot_tween.kill()
	slot_tween = PulseConfig.play(slot_root, PulseConfig.SLOT_SCALE)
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
	end_rewire()   # Rewired also changed the slot's type: put it back.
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
	AudioManager.play_sfx("burn")
	if not has_upgrade(Types.SlotUpgrade.BURNED):
		upgrades.append(Types.SlotUpgrade.BURNED)
	update_upgrades_display()
	await play_pulse_animation()


func play_burn_animation() -> void:
	AudioManager.play_sfx("burn")
	if slot_tween and slot_tween.is_running():
		slot_tween.kill()
	slot_tween = create_tween()
	var original_modulate := slot_root.modulate
	slot_tween.tween_property(slot_root, "modulate", Color(2.0, 0.7, 0.1, 1.0), 0.1)
	slot_tween.tween_property(slot_root, "modulate", original_modulate, 0.25)
	await slot_tween.finished


func is_disabled() -> bool:
	return has_upgrade(Types.SlotUpgrade.DISABLED)


func apply_disabled(turns: int = 0) -> void:
	disabled_turns = turns
	if not has_upgrade(Types.SlotUpgrade.DISABLED):
		upgrades.append(Types.SlotUpgrade.DISABLED)
	update_upgrades_display()
	await play_pulse_animation()


func tick_disabled() -> void:
	if not has_upgrade(Types.SlotUpgrade.DISABLED):
		return
	if disabled_turns == 0:  # permanent — never expires
		return
	disabled_turns -= 1
	if disabled_turns == 0:
		remove_upgrade(Types.SlotUpgrade.DISABLED)
	else:
		update_upgrades_display()


# ── Rewired ──────────────────────────────────────────────────────────────────

func is_rewired() -> bool:
	return has_upgrade(Types.SlotUpgrade.REWIRED)


# NOTHING slots can't be rewired.
func can_rewire() -> bool:
	return (original_slot_type if is_rewired() else slot_type) != Types.CardSlotType.NOTHING


# Rewires the slot for `turns` player turns: it becomes ARM, LEG or HEAD at random
# (never its own type), so another body part gets its slot bonus.
# Not cumulative: on a slot that is already rewired it only renews the turns.
# Counts down at the end of the player's turn (like Disabled), then the slot
# goes back to its original type. Returns false if the slot can't be rewired.
func apply_rewire(turns: int = 2) -> bool:
	if not can_rewire():
		return false
	rewired_turns = turns
	if not is_rewired():
		original_slot_type = slot_type
		var options: Array = [Types.CardSlotType.ARM, Types.CardSlotType.LEG, Types.CardSlotType.HEAD]
		options.erase(original_slot_type)
		slot_type = options[randi() % options.size()]
		upgrades.append(Types.SlotUpgrade.REWIRED)
		update_slot_display()
	update_upgrades_display()
	await play_pulse_animation()
	return true


# End of the player's turn.
func tick_rewire() -> void:
	if not is_rewired():
		return
	rewired_turns -= 1
	if rewired_turns <= 0:
		end_rewire()
	else:
		update_upgrades_display()


# Puts the slot back to its original type right away.
func end_rewire() -> void:
	if not is_rewired():
		return
	rewired_turns = 0
	slot_type = original_slot_type
	remove_upgrade(Types.SlotUpgrade.REWIRED)
	update_slot_display()


func set_crossed(crossed: bool) -> void:
	is_crossed = crossed
	# Disabled slots show a padlock instead; the X only marks "can't drop here" while dragging.
	cross_overlay.visible = crossed


func get_command_card() -> Card:
	if command_card:
		return command_card
	else:
		return null


# ── Chip Port UI ──────────────────────────────────────────────────────────────

const _PORT_STRIP_H: float = 30.0   # height of the port strip below the slot
const _PORT_STRIP_GAP: float = 0.0  # the strip is attached to the slot's bottom edge (chips sit in its ports)
const _BADGE_ROW_H: float = 26.0    # status badges (burn, power, rewire, lock…) go under the strip
const PORT_SIZE := Vector2(52.0, 28.0)   # one chip port (RamSocket)

func _build_chip_ports_ui() -> void:
	# Compute slot-type-matched header color
	var main_color: Color
	match slot_type:
		Types.CardSlotType.ARM:      main_color = Color(1.0, 0.6, 0.1, 1.0)
		Types.CardSlotType.LEG:      main_color = Color(0.4, 0.95, 0.8, 1.0)
		Types.CardSlotType.HEAD:     main_color = Color(0.2, 0.4, 0.9, 1.0)
		Types.CardSlotType.ACCESORY: main_color = Color(1.0, 0.2, 0.2, 1.0)
		_:                           main_color = Color(0.7, 0.7, 0.7, 1.0)

	var header_color := Color(
		lerp(main_color.r, 0.0, 0.75),
		lerp(main_color.g, 0.0, 0.75),
		lerp(main_color.b, 0.0, 0.75),
		1.0
	)

	# Slot bottom edge in SlotRoot local space is y = 128.
	# The strip goes BELOW that edge: above it, the card's type capsule (CardTypeTab)
	# sticks out, and a row of several ports would collide with it.
	var strip_top: float    = 128.0 + _PORT_STRIP_GAP
	var strip_bottom: float = strip_top + _PORT_STRIP_H

	_chip_ports_header = Panel.new()
	_chip_ports_header.offset_left   = -70.0
	_chip_ports_header.offset_top    = strip_top
	_chip_ports_header.offset_right  =  70.0
	_chip_ports_header.offset_bottom = strip_bottom
	_chip_ports_header_style = StyleBoxFlat.new()
	_chip_ports_header_style.bg_color = header_color
	_chip_ports_header_style.set_border_width_all(1)
	_chip_ports_header_style.border_color = Color(main_color, 0.45)
	_chip_ports_header_style.corner_radius_bottom_left = 8
	_chip_ports_header_style.corner_radius_bottom_right = 8

	_chip_ports_header_style.anti_aliasing = true
	_chip_ports_header.add_theme_stylebox_override("panel", _chip_ports_header_style)
	_chip_ports_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_ports_header.z_index = 92   # Above the slot effects (z 90), so plugged chips stay visible.
	slot_root.add_child(_chip_ports_header)

	# Row holding the port icons, centered inside the strip
	_chip_ports_row = HBoxContainer.new()
	_chip_ports_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_chip_ports_row.offset_left   = -104.0
	_chip_ports_row.offset_top    = strip_top
	_chip_ports_row.offset_right  =  104.0
	_chip_ports_row.offset_bottom = strip_bottom
	_chip_ports_row.add_theme_constant_override("separation", 4)
	_chip_ports_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_chip_ports_row.z_index = 93
	slot_root.add_child(_chip_ports_row)

	_rebuild_port_visuals()


func _rebuild_port_visuals() -> void:
	if not _chip_ports_row:
		return
	for child in _chip_ports_row.get_children():
		child.queue_free()
	for i in range(port_count):
		var chip_for_port: SlotChip = equipped_chip if i == 0 else null
		_chip_ports_row.add_child(_create_port_visual(chip_for_port))
	# The strip grows with the number of ports.
	var half := maxf(70.0, (port_count * (PORT_SIZE.x + 4.0) + 12.0) / 2.0)
	if _chip_ports_header:
		_chip_ports_header.offset_left = -half
		_chip_ports_header.offset_right = half
	_chip_ports_row.offset_left = -half
	_chip_ports_row.offset_right = half


# One chip port: a memory socket (RamSocket), with the chip's RAM stick in it.
func _create_port_visual(chip: SlotChip) -> PanelContainer:
	var port := PanelContainer.new()
	port.custom_minimum_size = PORT_SIZE
	port.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	var socket := RamSocket.new()
	socket.custom_minimum_size = PORT_SIZE
	socket.size = PORT_SIZE
	port.add_child(socket)
	var accent: Color = _chip_ports_header_style.border_color if _chip_ports_header_style else Color(0.35, 0.35, 0.4)
	socket.setup(chip, Color(accent, 1.0).darkened(0.2))

	if chip:
		port.mouse_entered.connect(_on_chip_port_hovered)
		port.mouse_exited.connect(_on_chip_port_unhovered)
	else:
		port.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return port


func _build_chip_tooltip_ui() -> void:
	_chip_tooltip = PanelContainer.new()
	_chip_tooltip.visible = false
	_chip_tooltip.z_index = 500
	_chip_tooltip.z_as_relative = false
	_chip_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_chip_tooltip.add_theme_stylebox_override("panel", UIStyle.tooltip_style())

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",   8)
	margin.add_theme_constant_override("margin_right",  8)
	margin.add_theme_constant_override("margin_top",    5)
	margin.add_theme_constant_override("margin_bottom", 5)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_tooltip.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	_chip_tooltip_title = Label.new()
	_chip_tooltip_title.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
	_chip_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_chip_tooltip_title)

	_chip_tooltip_desc = RichTextLabel.new()
	_chip_tooltip_desc.bbcode_enabled = true
	_chip_tooltip_desc.fit_content = true
	_chip_tooltip_desc.scroll_active = false
	_chip_tooltip_desc.meta_underlined = false
	_chip_tooltip_desc.custom_minimum_size = Vector2(140.0, 0.0)
	_chip_tooltip_desc.add_theme_font_size_override("normal_font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
	_chip_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_chip_tooltip_desc)

	_chip_tooltip_keyword_boxes = HBoxContainer.new()
	_chip_tooltip_keyword_boxes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_tooltip_keyword_boxes.add_theme_constant_override("separation", 4)
	vbox.add_child(_chip_tooltip_keyword_boxes)

	# Tooltip is a child of slot_root; positioned in its local coord space.
	# _on_chip_port_hovered will reposition it precisely when shown.
	_chip_tooltip.position = Vector2(-80.0, -200.0)
	slot_root.add_child(_chip_tooltip)


# ── Public chip management ─────────────────────────────────────────────────────

func pulse_chip_port() -> void:
	if not _chip_ports_row or _chip_ports_row.get_child_count() == 0:
		return
	var port: Control = _chip_ports_row.get_child(0)
	port.pivot_offset = port.size / 2.0
	await PulseConfig.play(port, PulseConfig.CHIP_SCALE).finished


func plug_chip(chip: SlotChip) -> void:
	equipped_chip = chip
	chip.on_slot_equipped(self)
	_rebuild_port_visuals()


func unplug_chip() -> void:
	if equipped_chip:
		equipped_chip.on_slot_removed(self)
		equipped_chip = null
	_rebuild_port_visuals()


# ── Tooltip hover callbacks ────────────────────────────────────────────────────

func _on_chip_port_hovered() -> void:
	if not equipped_chip or not _chip_tooltip:
		return
	_chip_tooltip_title.text = equipped_chip.chip_name
	_chip_tooltip.add_theme_stylebox_override("panel", UIStyle.tooltip_style(equipped_chip.color))
	_chip_tooltip_title.add_theme_color_override("font_color", equipped_chip.color)
	_chip_tooltip_desc.text = Keywords.apply_to_text(equipped_chip.description)
	_build_slot_keyword_boxes(equipped_chip.description)
	_chip_tooltip.reset_size()
	# Above the slot (below it, it would leave the screen), clear of the card's
	# type capsule that sticks out over the slot's top edge.
	var half_w: float = max(_chip_tooltip.get_minimum_size().x, 160.0) * 0.5
	var h: float = _chip_tooltip.get_combined_minimum_size().y
	_chip_tooltip.position = Vector2(-half_w, -_SLOT_SIZE.y / 2.0 - CardTypeTab.HEIGHT - 6.0 - h)
	_chip_tooltip.visible = true


func _build_slot_keyword_boxes(text: String) -> void:
	for child in _chip_tooltip_keyword_boxes.get_children():
		child.free()

	var found: Array[String] = []
	for keyword in Keywords.DEFINITIONS:
		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var pattern: String = entry.get("pattern", keyword)
		var regex := RegEx.new()
		regex.compile("(?i)" + pattern)
		if regex.search(text):
			found.append(keyword)

	if found.is_empty():
		return

	const BOX_HEIGHT_ESTIMATE := 88.0
	const MAX_COLUMN_HEIGHT := 200.0

	var current_col := _new_keyword_column()
	_chip_tooltip_keyword_boxes.add_child(current_col)
	var col_height := 0.0

	for keyword in found:
		if col_height + BOX_HEIGHT_ESTIMATE > MAX_COLUMN_HEIGHT and col_height > 0.0:
			current_col = _new_keyword_column()
			_chip_tooltip_keyword_boxes.add_child(current_col)
			col_height = 0.0

		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var kw_color: Color = entry["color"]
		var kw_desc: String = entry["description"]

		var panel := PanelContainer.new()
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.custom_minimum_size = Vector2(136, 0)
		panel.add_theme_stylebox_override("panel", UIStyle.keyword_style(kw_color))
		current_col.add_child(panel)

		var margin := MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_theme_constant_override("margin_left", 9)
		margin.add_theme_constant_override("margin_top", 5)
		margin.add_theme_constant_override("margin_right", 7)
		margin.add_theme_constant_override("margin_bottom", 6)
		panel.add_child(margin)

		var inner_vbox := VBoxContainer.new()
		inner_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_vbox.add_theme_constant_override("separation", 2)
		margin.add_child(inner_vbox)

		var title_lbl := Label.new()
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.text = keyword
		title_lbl.add_theme_color_override("font_color", kw_color)
		title_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
		inner_vbox.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc_lbl.text = kw_desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size = Vector2(120, 0)
		desc_lbl.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
		inner_vbox.add_child(desc_lbl)

		col_height += BOX_HEIGHT_ESTIMATE


func _new_keyword_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	return col


func _on_chip_port_unhovered() -> void:
	if _chip_tooltip:
		_chip_tooltip.visible = false
