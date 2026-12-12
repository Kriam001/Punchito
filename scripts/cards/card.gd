extends Node2D
class_name Card

# Card layout (scenes/cards/card.tscn, 176×240, CardRoot centred at 88,120), top to bottom:
#   CardTypeTab      built in code: capsule over the top edge, from the  → rarity
#                    top-right corner: body part icons, then kind symbols (sword /
#                    bulb / arrow / bolt). No text: those symbols always mean the
#                    part and the kind, as in Chain {ARM}.
#   CardFrame        Panel built in code: rounded border + background   → rarity
#   CardNameBox      name                                               → rarity
#   CardArtBox       animated backdrop (card_art shader)                → rarity
#     └ CardArtIcon  illustration drawn in code (scripts/art)           → body part colour
#   CardEffectBox    effect text                                        → rarity
#   CardSlotBonusBox slot bonus text                                    → rarity
# Colours live in CardStyle (scripts/cards/card_style.gd); update_card_display() applies them.
# Each card's script sets card_type, card_subtype and rarity in _init().
#   CardChipPorts    built in code: chip ports on the left edge (scripts/chips/card_chips/)

const PulseConfig = preload("res://scripts/animations/PulseConfig.gd")

#Signals
signal card_hovered(card: Card)
signal card_unhovered(card: Card)
signal card_drag_started(card: Card)
signal card_drag_ended(card: Card)

var card_interaction_manager: CardInteractionManager
var player: Player
var enemy: Enemy

#Card logic values
var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
var release_zone: Area2D = null
var default_release_zone: Area2D = null
var current_slot: Slot = null
var card_being_showed: bool = false
var tween: Tween = null
var _hovering_labels: int = 0
var card_z_index_before_showing: int
var card_type: Types.CardSlotType = Types.CardSlotType.NOTHING
var is_empowered: bool = false     # Permanent: the card always triggers twice (keyword).
var temp_empowered: bool = false   # This sequence only (empower_next_card); cleared after the sequence.
var is_buffered: bool = false      # Permanent: card is never discarded at end of turn (keyword).
var is_temp_buffered: bool = false # Temporary: protects for one turn only (e.g. Recall chip).
var is_recalled: bool = false
var is_split_second: bool = false  # Free execution: doesn't consume the normal execution for the turn.
var is_echo: bool = false          # Executes an additional time at the end of the sequence.
var is_unplayable: bool = false    # Can't be placed in any slot (Scrap cards); it just takes up room.

# Kind of card, shown as a symbol in the capsule over the top edge (see CardTypeTab).
# SCRAP: junk that hinders the player (Rusted scrap…). Enemies put it in the deck
# with Deck.add_card_to_combat(); it never shows up in rewards or the shop.
enum CardSubtype {ATTACK, ABILITY, POWER, SCRAP}  # ABILITY: temporary effects. POWER: permanent for the combat (with Purge).
var card_subtype: CardSubtype = CardSubtype.ATTACK
# Rarity sets the colours of the card itself (see CardStyle.RARITY_PALETTES).
enum Rarity {COMMON, UNCOMMON, RARE, MYTHIC}
var rarity: Rarity = Rarity.COMMON

#Card visual and combat values
var scene_path: String = ""

# ── Card chips (scripts/chips/card_chips/card_chip.gd) ──
# Position of this card in GameState.deck_card_scenes (-1 = not a deck card, e.g. Scrap).
var deck_index: int = -1
# How many card chips the card can carry (ports on its left edge).
var chip_ports: int = 1
var card_chips: Array[CardChip] = []
var _chip_ports_view: CardChipPorts = null
var card_name: String = "Carta Genérica"
var times_used: int = 0
var effect_text: String = "Hace algo especial"
var damage: int = 0
var force: int = 0
var uppercut_bonus: int = 0
var shield: int = 0
var purge: bool = false
# Set by chips/effects to remove this card for the current combat only (not permanently).
var combat_purge: bool = false
var bonus_slot_effect: String = ""

# Context set by ScoreManager before executing each card in a sequence.
var previous_executed_card: Card = null
var is_opener: bool = false # true if this is the first card executed this turn
var is_finisher: bool = false # true if this is the last card executed this turn
var is_node: bool = false # true if there is a card both before and after this one

func set_previous_executed_card(prev: Card) -> void:
	previous_executed_card = prev

func clear_previous_executed_card() -> void:
	previous_executed_card = null

func previous_was_type(t: Types.CardSlotType) -> bool:
	return previous_executed_card != null and previous_executed_card.card_type == t

#Card animation times
var up_time: float = 0.2
var down_time: float = 0.2
var total_animation_time: float

@onready var card_root: Node2D = $CardRoot
@onready var card_background: ColorRect = $CardRoot/CardBackground
@onready var name_label: Label = $CardRoot/CardNameBox/CardNameLabel
@onready var effect_label: RichTextLabel = $CardRoot/CardEffectBox/CardEffectLabel
@onready var card_selection_area: Area2D = $CardRoot/CardSelectionArea
@onready var playable_area: Area2D = $CardRoot/CardPlayableArea
@onready var initial_position_before_showing_card: Vector2
@onready var card_name_box: ColorRect = $CardRoot/CardNameBox
@onready var card_art_box: ColorRect = $CardRoot/CardArtBox
@onready var card_effect_box: ColorRect = $CardRoot/CardEffectBox
@onready var card_slot_bonus_box: ColorRect = $CardRoot/CardSlotBonusBox
@onready var card_slot_bonus_label: RichTextLabel = $CardRoot/CardSlotBonusBox/CardSlotBonusLabel
@onready var _keyword_tooltip_panel: HBoxContainer = $CardRoot/KeywordTooltipContainer


func _ready() -> void:
	if card_interaction_manager == null:
		card_interaction_manager = get_tree().current_scene.get_node_or_null("CardInteractionManager")
	if player == null:
		player = get_tree().current_scene.get_node_or_null("Player")
	if enemy == null:
		enemy = get_tree().current_scene.get_node_or_null("Enemy")
	if release_zone == null:
		var hand_zone = get_tree().current_scene.get_node_or_null("HandZone")
		if hand_zone:
			release_zone = hand_zone.get_node_or_null("HandZoneArea")
			default_release_zone = release_zone
	total_animation_time = up_time + down_time
	# Ensure the tooltip container always renders above everything else in the scene.
	_keyword_tooltip_panel.z_as_relative = false
	_keyword_tooltip_panel.z_index = 500
	_build_card_visuals()
	effect_label.mouse_entered.connect(_on_text_label_mouse_entered)
	effect_label.mouse_exited.connect(_on_text_label_mouse_exited)
	card_slot_bonus_label.mouse_entered.connect(_on_text_label_mouse_entered)
	card_slot_bonus_label.mouse_exited.connect(_on_text_label_mouse_exited)
	update_card_display()
	#card_z_index_before_showing = z_index

	
func _process(_delta: float) -> void:
	if not is_inside_tree():
		return
	if is_dragging:
		global_position = get_global_mouse_position() - drag_offset
	# Live values: redraw when a slot bonus, Strength, Exposed, the sequence… change them.
	if is_node_ready() and _live_key != "" and _get_live_key() != _live_key:
		update_card_display()
	elif _pulse_end_ms > 0:
		if Time.get_ticks_msec() > _pulse_end_ms:
			# The pulses are over: redraw without their tags.
			_pulse_end_ms = 0
			update_card_display()
		else:
			# TextFxPulse animates with the clock: redraw the texts every frame.
			effect_label.queue_redraw()
			card_slot_bonus_label.queue_redraw()


#Virtual effect that is overwritten by every card subclass
func card_special_effect(_player: Player, _enemy: Enemy) -> void:
	await get_tree().process_frame
	

func set_interaction_enabled(enabled: bool) -> void:
	card_selection_area.input_pickable = enabled


# Strength of the player, Momentum included (Player.strength adds it), plus the
# character passive for ATTACK cards of its part (e.g. Punchito: punches +1, kicks -1).
func get_strength_bonus(p: Player) -> int:
	var bonus: int = p.strength if p != null else 0
	if card_subtype == CardSubtype.ATTACK:
		bonus += GameState.get_attack_bonus(card_type)
	return bonus


# ── Card values: one calculation for the text and for the execution ─────────
# Every number of a card (hits, shield, Strength, turns…) is a "value". The card's
# text writes it as a placeholder, and card_special_effect asks get_value() for it,
# so what the card says and what it does are always the same number.
#   {hits}       → get_value("hits")        (base: damage)
#   {shield}     → get_value("shield")      (base: shield)
#   {name}       → get_value("name")        (base: base_values["name"])
#   {momentum:3} → get_value("momentum", 3) (another base: Springboard's Opener…)
# Names are lowercase; {ARM}, {LEG}… are part icons (PartIcons), not values.
#
# get_value adds, in this order:
#   1. the base;
#   2. flat extras: the card's extras that are active (slot bonus, Chain, Opener,
#      Finisher, Node, Riposte…), the slot chip (Offensive Chip) and, for hits,
#      the character passive, Strength and Momentum (get_strength_bonus);
#   3. percentages, for hits only and only with the card in a slot: Weakened
#      (rounded down), Exposed (rounded up)… through player.modify_attack_damage.
# One value is for ONE execution: a powered slot or Empowered repeat it.
#
# Extras: slot_bonus_values = {"hits": 2} covers the usual "Slot bonus: +2 …".
# Other conditions go in get_condition_extras(), made with extra(): for example
#   extra("hits", 3, chained_after(Types.CardSlotType.ARM), "Chain")
# The last argument is the effect text line it belongs to (the line that starts
# with it): with the card in a slot, that line shines while the extra is active
# and looks switched off ([dim]) while it is not; in the hand it looks normal.
# The slot bonus does the same with the Slot bonus text. When one switches on its
# letters pulse ([pop], TextFxPulse) and "bonus_on" sounds; when it switches off, "bonus_off".
# A number that changes pulses too. An extra with amount 0 only lights its line
# ("instead" effects change the base in get_base() and light their line this way).
# A card being dragged counts as out of its slot (is_placed), like in the hand.
# The sequence context (opener, finisher, previous card…) comes from the cards
# now in the slots, so it is the same while placing cards and while executing.
const LINE_SLOT := "slot"
const HITS_UP_COLOR := "#7dff8a"
const HITS_DOWN_COLOR := "#ff6b6b"
# Glow around the letters of an active bonus / condition (their colour stays).
const LIT_OUTLINE := "[outline_size=6][outline_color=#ffe08a66]"
const LIT_OUTLINE_END := "[/outline_color][/outline_size]"
# Chip icon shown before each card chip's text, tinted with the chip's colour.
const CHIP_ICON_PATH := "res://sprites/ui/card_chip_icon.png"
const CHIP_ICON_SIZE := 13
var base_values: Dictionary = {}
var slot_bonus_values: Dictionary = {}
var _live_key: String = ""
var _value_regex: RegEx = null
# Lit lines: line tag → 1 on, -1 off (in a slot, not active), 0 neutral.
var _line_states: Dictionary = {}
var _line_states_ready := false
var _shown_numbers: Dictionary = {}   # number position in the text → value shown
var _pulses: Dictionary = {}          # "line:<tag>" / "num:<i>" → start (ms)
var _pulse_end_ms: int = 0
static var _last_bonus_sfx_ms: Dictionary = {}   # sound → last time (ms)


func _get_player_for_display() -> Player:
	return player if player != null and is_instance_valid(player) else null


# Base of a value before any extra. Override for "instead" effects (Springboard).
func get_base(stat: String) -> int:
	match stat:
		"hits":
			return damage
		"shield":
			return shield
	return int(base_values.get(stat, 0))


# One flat extra of the card (see the comment above).
func extra(stat: String, amount: int, active: bool, line: String) -> Dictionary:
	return {"stat": stat, "amount": amount, "active": active, "line": line}


# Conditional extras of the card besides the slot bonus. Override in the card.
func get_condition_extras() -> Array:
	return []


func get_extras() -> Array:
	var out: Array = []
	var bonus := has_bonus()
	for stat in slot_bonus_values:
		out.append(extra(stat, slot_bonus_values[stat], bonus, LINE_SLOT))
	out.append_array(get_condition_extras())
	return out


# The final number of a value for one execution (see the comment above).
func get_value(stat: String, base_override: int = -1) -> int:
	var v: int = base_override if base_override >= 0 else get_base(stat)
	for e in get_extras():
		if e.active and e.stat == stat:
			v += e.amount
	if is_placed() and current_slot.equipped_chip:
		v += current_slot.equipped_chip.get_card_value_bonus(self, stat)
	if stat == "hits":
		var p := _get_player_for_display()
		v = maxi(0, v + get_strength_bonus(p))
		# Percentages (Weakened, Exposed…) act on the final number, which is only
		# known once the card is in a slot (slot bonus, chip, conditions): in the
		# hand the card shows the base and the general flat extras only.
		if p != null and is_placed():
			v = p.modify_attack_damage(v)
	return maxi(0, v)


# Kept for older callers: the hits shown for a base number.
func get_display_hits(base: int) -> int:
	return get_value("hits", base)


# ── Sequence context (the cards now in the slots, left to right) ──

# In a slot and not being dragged out of it: a dragged card shows the hand values.
func is_placed() -> bool:
	return current_slot != null and is_instance_valid(current_slot) and not is_dragging


func _sequence_index() -> int:
	if not is_placed():
		return -1
	return get_sequence_cards().find(self)


func in_opener() -> bool:
	return _sequence_index() == 0


func in_finisher() -> bool:
	var i := _sequence_index()
	return i >= 0 and i == count_sequence_cards() - 1


func in_node() -> bool:
	var i := _sequence_index()
	return i > 0 and i < count_sequence_cards() - 1


# The card right before this one in the sequence (Chain), or null.
func previous_in_sequence() -> Card:
	var i := _sequence_index()
	return get_sequence_cards()[i - 1] if i > 0 else null


func chained_after(t: int) -> bool:
	var prev := previous_in_sequence()
	return prev != null and prev.card_type == t


# ── Text with live values ──

# Changes whenever something shown on the card would change.
func _get_live_key() -> String:
	if not is_inside_tree():
		return ""
	var parts: Array = [has_bonus(), is_placed()]
	for e in get_extras():
		parts.append(e.active)
	if effect_text.contains("{"):
		if _value_regex == null:
			_value_regex = RegEx.new()
			_value_regex.compile("\\{([a-z_]+)(?::(\\d+))?\\}")
		for m in _value_regex.search_all(effect_text):
			parts.append(get_value(m.get_string(1), -1 if m.get_string(2).is_empty() else int(m.get_string(2))))
	return str(parts)


# text with its value placeholders replaced. colored: green / red when the number
# differs from the printed base.
func _fill_values(text: String, colored: bool, pulse_scope: String = "") -> String:
	if not text.contains("{"):
		return text
	if _value_regex == null:
		_value_regex = RegEx.new()
		_value_regex.compile("\\{([a-z_]+)(?::(\\d+))?\\}")
	var result := ""
	var last := 0
	for m in _value_regex.search_all(text):
		var stat := m.get_string(1)
		var base: int = get_base(stat) if m.get_string(2).is_empty() else int(m.get_string(2))
		var shown := get_value(stat, -1 if m.get_string(2).is_empty() else base)
		var num := str(shown)
		if colored and shown != base:
			num = "[color=%s]%s[/color]" % [HITS_UP_COLOR if shown > base else HITS_DOWN_COLOR, num]
		if colored:
			# A number that changes pulses (see TextFxPulse).
			var key := "num:%s:%d" % [pulse_scope, m.get_start()]
			if _shown_numbers.has(key) and _shown_numbers[key] != shown:
				_start_pulse(key)
			_shown_numbers[key] = shown
			num = _pulse_wrap(key, num)
		result += text.substr(last, m.get_start() - last) + num
		last = m.get_end()
		# "1 times" → "1 time", "1 turns" → "1 turn"…
		if shown == 1:
			for word in [" times", " turns", " cards"]:
				if text.substr(last).begins_with(word):
					result += word.substr(0, word.length() - 1)
					last += word.length()
					break
	return result + text.substr(last)


# State of each line with an extra (LINE_SLOT = the Slot bonus text):
# 1 on, -1 off (in a slot but not active), 0 neutral (not in a slot).
func _get_line_states() -> Dictionary:
	var out: Dictionary = {}
	var placed := is_placed()
	if not bonus_slot_effect.is_empty():
		out[LINE_SLOT] = (1 if has_bonus() else -1) if placed else 0
	for e in get_condition_extras():
		if not placed:
			out[e.line] = 0
		elif e.active or out.get(e.line, -1) == 1:
			out[e.line] = 1
		else:
			out[e.line] = -1
	return out


# Compares the line states with the last ones: pulses and sounds the changes.
func _update_line_states() -> void:
	var states := _get_line_states()
	var turned_on := false
	var turned_off := false
	if _line_states_ready:
		for tag in states:
			var old: int = _line_states.get(tag, 0)
			if states[tag] == 1 and old != 1:
				_start_pulse("line:" + tag)
				turned_on = true
			elif states[tag] == -1 and old == 1:
				turned_off = true
	_line_states = states
	_line_states_ready = true
	if is_inside_tree() and is_visible_in_tree():
		# When several cards change together: one "on" and one "off" at most
		# (two equal sounds play once; the two different ones play together).
		if turned_on:
			_play_bonus_sfx("bonus_on")
		if turned_off:
			_play_bonus_sfx("bonus_off")


static func _play_bonus_sfx(sound: String) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last_bonus_sfx_ms.get(sound, -1000)) > 90:
		_last_bonus_sfx_ms[sound] = now
		AudioManager.play_sfx(sound)


func _start_pulse(key: String) -> void:
	var now := Time.get_ticks_msec()
	_pulses[key] = now
	_pulse_end_ms = maxi(_pulse_end_ms, now + int(TextFxPulse.DURATION * 1000.0) + 40)


func _pulse_wrap(key: String, text: String) -> String:
	if not _pulses.has(key):
		return text
	var at: int = _pulses[key]
	if Time.get_ticks_msec() - at > int(TextFxPulse.DURATION * 1000.0):
		_pulses.erase(key)
		return text
	return "[pop at=%d]%s[/pop]" % [at, text]


# A line's BBCode as its state shows it: shining (and pulsing if it just switched
# on), switched off, or as it is.
func _style_line(tag: String, line: String) -> String:
	match int(_line_states.get(tag, 0)):
		1:
			return LIT_OUTLINE + _pulse_wrap("line:" + tag, line) + LIT_OUTLINE_END
		-1:
			return "[dim]" + _dim_images(line) + "[/dim]"
	return line


# [img … color=#rrggbb] icons are not glyphs: dim their colour by hand.
func _dim_images(line: String) -> String:
	var re := RegEx.new()
	re.compile("(\\[img[^\\]]*color=#)([0-9a-fA-F]{6,8})")
	var out := ""
	var last := 0
	for m in re.search_all(line):
		out += line.substr(last, m.get_start(2) - last)
		out += TextFxDim.dim_color(Color.html(m.get_string(2))).to_html(false)
		last = m.get_end(2)
	return out + line.substr(last)


# The card's own text plus one line per card chip, as BBCode for a RichTextLabel:
# keywords coloured, live numbers coloured and a chip icon before each chip's text.
func get_effect_bbcode() -> String:
	var lines: Array = []
	var n := 0
	for raw in effect_text.split("\n"):
		# Numbers first: a keyword inside a placeholder ({shield}) must not be coloured.
		var line := Keywords.apply_to_text(_fill_values(raw, true, str(n)))
		n += 1
		for tag in _line_states:
			if tag != LINE_SLOT and raw.begins_with(tag):
				line = _style_line(tag, line)
				break
		lines.append(line)
	var t := "\n".join(lines)
	for chip in card_chips:
		if chip == null or chip.card_text.is_empty():
			continue
		t += "\n[img=%dx%d color=#%s]%s[/img] %s" % [
			CHIP_ICON_SIZE, CHIP_ICON_SIZE, chip.color.lightened(0.15).to_html(false),
			CHIP_ICON_PATH, Keywords.apply_to_text(chip.card_text)]
	return t


# Same text without BBCode (for finding keywords, tooltips…).
func get_effect_plain_text() -> String:
	var t := _fill_values(effect_text, false)
	for chip in card_chips:
		if chip != null and not chip.card_text.is_empty():
			t += "\n" + chip.card_text
	return t


# ── Sequence helpers (for cards that look at or change the other slots) ──────

func _get_command_zone() -> CommandZone:
	if current_slot and current_slot.get_parent() is CommandZone:
		return current_slot.get_parent()
	if is_inside_tree():
		return get_tree().current_scene.get_node_or_null("CommandZone")
	return null


# Cards placed in the slots this turn, left to right (the sequence). A card being
# dragged out of its slot does not count.
func get_sequence_cards() -> Array[Card]:
	var zone := _get_command_zone()
	if zone == null:
		return []
	var out: Array[Card] = []
	for c in zone.get_command_cards_in_slots():
		if not c.is_dragging:
			out.append(c)
	return out


func count_sequence_cards() -> int:
	return get_sequence_cards().size()


# Slots to the right of this card's slot, in order.
func get_following_slots() -> Array[Slot]:
	var result: Array[Slot] = []
	var zone := _get_command_zone()
	if zone == null or current_slot == null:
		return result
	var found := false
	for slot in zone.get_slots_in_command_zone():
		if found:
			result.append(slot)
		elif slot == current_slot:
			found = true
	return result


# The next card of the sequence after this one (skips empty slots), or null.
func get_next_card_in_sequence() -> Card:
	for slot in get_following_slots():
		var c: Card = slot.get_command_card()
		if c:
			return c
	return null


# Empowers the next card of the sequence for this sequence only.
# Works because ScoreManager reads Empowered when it reaches each slot.
# Returns the card, or null if there is none.
func empower_next_card() -> Card:
	var next := get_next_card_in_sequence()
	if next:
		next.temp_empowered = true
	return next


# True if `chip` can be plugged into this card: a free port, not a Scrap card,
# and the chip would change something (e.g. the card doesn't have its keyword yet).
func can_take_chip(chip: CardChip) -> bool:
	if card_subtype == CardSubtype.SCRAP or is_unplayable:
		return false
	return card_chips.size() < chip_ports and chip.can_apply_to(self)


# Script paths of the card chips plugged into this card, in port order.
# With them a viewer can rebuild the card exactly: see make_with_chips().
func get_chip_paths() -> Array[String]:
	var out: Array[String] = []
	for chip in card_chips:
		out.append(chip.get_script().resource_path)
	return out


# A new card from its scene with these card chips plugged in (for viewers).
static func make_with_chips(scene_path: String, chip_paths: Array = []) -> Card:
	var card: Card = load(scene_path).instantiate()
	card.scene_path = scene_path
	for chip_path in chip_paths:
		card.attach_chip((load(chip_path) as GDScript).new())
	return card


# Plugs a card chip into the next free port and applies its effect.
func attach_chip(chip: CardChip) -> void:
	card_chips.append(chip)
	chip.apply_to_card(self)
	# The chip's text is not added to effect_text: get_effect_bbcode() shows it
	# below the card's own text, after a chip icon in the chip's colour.
	if is_node_ready():
		update_card_display()


func has_bonus() -> bool:
	if not is_placed():
		return false
	if current_slot.equipped_chip and current_slot.equipped_chip.forces_slot_bonus:
		return true
	return card_type == current_slot.slot_type

	
var _text_fx_installed := false

# [pop] and [dim] for the effect and Slot bonus texts (TextFxPulse, TextFxDim).
func _install_text_fx() -> void:
	if _text_fx_installed:
		return
	_text_fx_installed = true
	for label in [effect_label, card_slot_bonus_label]:
		label.install_effect(TextFxPulse.new())
		label.install_effect(TextFxDim.new())


func update_card_display():
	name_label.text = card_name
	adjust_font_for_label(name_label, card_name_box.size.x, card_name_box.size.y, UIConfig.CARD_NAME_MAX_FONT_SIZE)
	_live_key = _get_live_key()
	_install_text_fx()
	_update_line_states()
	effect_label.text = "[center]" + get_effect_bbcode() + "[/center]"
	effect_label.add_theme_font_size_override("normal_font_size", UIConfig.CARD_EFFECT_FONT_SIZE)
	effect_label.meta_underlined = false
	_center_effect_label_vertically.call_deferred()
	card_slot_bonus_label.text = "[center]" + _style_line(LINE_SLOT, Keywords.apply_to_text(bonus_slot_effect)) + "[/center]"
	card_slot_bonus_label.add_theme_font_size_override("normal_font_size", UIConfig.CARD_EFFECT_FONT_SIZE)
	card_slot_bonus_label.meta_underlined = false
	_center_slot_bonus_label_vertically.call_deferred()

	# Body part → illustration colour only. Rarity → the card's own colours.
	var part_color: Color = CardStyle.part_color(card_type)
	var pal: Dictionary = CardStyle.rarity_palette(rarity)
	if card_name_box:
		card_name_box.color = pal.box
	if card_art_box:
		card_art_box.color = pal.panel
	if card_effect_box:
		card_effect_box.color = pal.panel
	if card_slot_bonus_box:
		card_slot_bonus_box.color = pal.panel


	_frame_base_border = pal.accent
	if _frame_style:
		_frame_style.bg_color = pal.frame
		_apply_frame_state(_frame_base_border, Color(0, 0, 0, 0.55), 6)
	if _art_rect and _art_rect.material:
		var mat := _art_rect.material as ShaderMaterial
		mat.set_shader_parameter("main_color", pal.backdrop)
		mat.set_shader_parameter("emblem", -1)   # The CardArtIcon draws the illustration.
	if _art_icon:
		_art_icon.setup(card_name, card_type, card_subtype, part_color)
	if _type_tab:
		_type_tab.setup([card_type], [card_subtype], pal.frame, pal.accent,
			card_background.offset_top, card_background.offset_right)
	if _chip_ports_view:
		_chip_ports_view.setup(chip_ports, card_chips, pal.accent)

	# All text is white against the dark backgrounds.
	name_label.modulate = Color(1, 1, 1, 1)
	name_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	effect_label.add_theme_color_override("default_color", Color(1, 1, 1, 1))
	card_slot_bonus_label.add_theme_color_override("default_color", Color(1, 1, 1, 1))
	
	
func _center_effect_label_vertically() -> void:
	var content_h := float(effect_label.get_content_height())
	var box_h := card_effect_box.size.y
	effect_label.offset_top = max(0.0, (box_h - content_h) / 2.0)


func _center_slot_bonus_label_vertically() -> void:
	var content_h := float(card_slot_bonus_label.get_content_height())
	var box_h := card_slot_bonus_box.size.y
	card_slot_bonus_label.offset_top = max(0.0, (box_h - content_h) / 2.0)


func _build_keyword_boxes() -> void:
	for child in _keyword_tooltip_panel.get_children():
		child.queue_free()

	# Collect keywords present in either text
	var found: Array[String] = []
	var combined := get_effect_plain_text() + " " + bonus_slot_effect
	for keyword in Keywords.DEFINITIONS:
		var entry: Dictionary = Keywords.DEFINITIONS[keyword]
		var pattern: String = entry.get("pattern", keyword)
		var regex := RegEx.new()
		regex.compile("(?i)" + pattern)
		if regex.search(combined):
			found.append(keyword)

	if found.is_empty():
		return

	# Card height is 240px. Estimate each box height to decide when to start a new column.
	# Estimate: title (~12px) + desc (~10px per line, ~12 chars/line at 100px wide, 8px font) + margins (8px) + separation (4px)
	const MAX_COLUMN_HEIGHT := 230.0
	const BOX_HEIGHT_ESTIMATE := 88.0

	var current_col := _new_tooltip_column()
	_keyword_tooltip_panel.add_child(current_col)
	var col_height := 0.0

	for keyword in found:
		if col_height + BOX_HEIGHT_ESTIMATE > MAX_COLUMN_HEIGHT and col_height > 0.0:
			current_col = _new_tooltip_column()
			_keyword_tooltip_panel.add_child(current_col)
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

		var title_label := Label.new()
		title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_label.text = keyword
		title_label.add_theme_color_override("font_color", kw_color)
		title_label.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_TITLE_FONT_SIZE)
		inner_vbox.add_child(title_label)

		var desc_label := Label.new()
		desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc_label.text = kw_desc
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_label.custom_minimum_size = Vector2(120, 0)
		desc_label.add_theme_font_size_override("font_size", UIConfig.TOOLTIP_KEYWORD_DESC_FONT_SIZE)
		inner_vbox.add_child(desc_label)

		col_height += BOX_HEIGHT_ESTIMATE


func _new_tooltip_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	return col


func show_keyword_tooltip() -> void:
	_build_keyword_boxes()
	_keyword_tooltip_panel.visible = true


func hide_keyword_tooltip() -> void:
	_keyword_tooltip_panel.visible = false


func _on_text_label_mouse_entered() -> void:
	_hovering_labels += 1
	if _hovering_labels == 1:
		show_keyword_tooltip()


func _on_text_label_mouse_exited() -> void:
	_hovering_labels = max(0, _hovering_labels - 1)
	if _hovering_labels == 0:
		hide_keyword_tooltip()


func get_card_size() -> Vector2:
	return card_background.size


func adjust_font_for_label(label: Label, max_width: float, max_height: float, max_font_size: int = 12) -> void:
	"""
	Adjusts the font size of a label so text fits within given dimensions.
	Allows text to wrap to multiple lines and reduces font size until everything fits.
	
	Args:
		label: The Label node to adjust
		max_width: Maximum width in pixels
		max_height: Maximum height in pixels
		max_font_size: Starting/maximum font size
	"""
	var min_font_size = 4
	var current_font_size = max_font_size
	var padding_ratio = 0.95 # Leave 5% padding
	
	max_width *= padding_ratio
	max_height *= padding_ratio
	
	# Try font sizes from largest to smallest until text fits
	while current_font_size >= min_font_size:
		label.add_theme_font_size_override("font_size", current_font_size)
		label.custom_minimum_size = Vector2.ZERO
		var text_size = label.get_minimum_size()
		if text_size.x <= max_width and text_size.y <= max_height:
			return
		current_font_size -= 1

	# Use minimum font size if nothing else fits
	label.add_theme_font_size_override("font_size", min_font_size)
	label.custom_minimum_size = Vector2.ZERO


func get_card_position() -> Vector2:
	return card_background.global_position


# Size on screen: the hand and the command zone are drawn smaller (scale 0.8 in
# combat_ui.tscn), so anything mixed with global positions must use this one.
func get_card_screen_size() -> Vector2:
	return get_card_size() * get_global_transform().get_scale().abs()
	
	
# ── Card frame visuals ────────────────────────────────────────────────────────

const _CARD_ART_SHADER := preload("res://shaders/card_art.gdshader")
const _HIGHLIGHT_HOVER := Color(1.0, 0.62, 0.15, 1.0)
const _HIGHLIGHT_SLOT := Color(0.45, 1.0, 0.3, 1.0)
const _HIGHLIGHT_FORBIDDEN := Color(1.0, 0.2, 0.2, 1.0)

var _frame_style: StyleBoxFlat = null
var _frame_base_border: Color = Color(0.5, 0.5, 0.6, 1.0)
var _art_rect: ColorRect = null
var _art_icon: CardArtIcon = null
var _type_tab: CardTypeTab = null


# Builds the rounded frame (drawn behind the card boxes) and the animated
# placeholder illustration inside the art box. CardBackground is kept for its
# size/position (used by the layout code) but is no longer drawn.
func _build_card_visuals() -> void:
	card_background.color = Color(0, 0, 0, 0)

	_frame_style = StyleBoxFlat.new()
	_frame_style.set_corner_radius_all(12)
	_frame_style.set_border_width_all(3)
	_frame_style.anti_aliasing = true
	var frame := Panel.new()
	frame.name = "CardFrame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.offset_left = card_background.offset_left
	frame.offset_top = card_background.offset_top
	frame.offset_right = card_background.offset_right
	frame.offset_bottom = card_background.offset_bottom
	frame.add_theme_stylebox_override("panel", _frame_style)
	card_root.add_child(frame)
	card_root.move_child(frame, 0)

	_art_rect = ColorRect.new()
	_art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art_rect.size = card_art_box.size
	var mat := ShaderMaterial.new()
	mat.shader = _CARD_ART_SHADER
	mat.set_shader_parameter("aspect", card_art_box.size.x / max(card_art_box.size.y, 1.0))
	mat.set_shader_parameter("seed", randf())
	_art_rect.material = mat
	card_art_box.add_child(_art_rect)

	# Illustration that matches the card's name (drawn over the animated backdrop).
	_art_icon = CardArtIcon.new()
	_art_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art_icon.size = card_art_box.size
	card_art_box.add_child(_art_icon)

	# Body part + kind capsule over the top edge, behind the frame so it looks attached.
	_type_tab = CardTypeTab.new()
	_type_tab.name = "CardTypeTab"
	card_root.add_child(_type_tab)
	card_root.move_child(_type_tab, 0)

	# Card chip ports on the left edge, from the top-left corner downwards.
	_chip_ports_view = CardChipPorts.new()
	_chip_ports_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_ports_view.position = Vector2(card_background.offset_left, card_background.offset_top)
	_chip_ports_view.size = Vector2(1.0, card_background.size.y)
	card_root.add_child(_chip_ports_view)


func _apply_frame_state(border: Color, glow: Color, glow_size: int) -> void:
	if not _frame_style:
		return
	_frame_style.border_color = border
	if _type_tab:
		_type_tab.set_border(border)   # The capsule follows the frame (hover, slot highlight).
	_frame_style.shadow_color = glow
	_frame_style.shadow_size = glow_size
	_frame_style.shadow_offset = Vector2(0, 4) if glow.r + glow.g + glow.b < 0.1 else Vector2.ZERO


func highlight():
	# Hovered: orange border with a warm glow.
	_apply_frame_state(_HIGHLIGHT_HOVER, Color(_HIGHLIGHT_HOVER, 0.6), 12)


func highlight2():
	# Over a valid slot (or chosen): green border and glow.
	_apply_frame_state(_HIGHLIGHT_SLOT, Color(_HIGHLIGHT_SLOT, 0.55), 14)


func highlight_forbidden():
	# Over a blocked slot: red border and glow.
	_apply_frame_state(_HIGHLIGHT_FORBIDDEN, Color(_HIGHLIGHT_FORBIDDEN, 0.6), 14)


func unhighlight():
	if is_dragging:
		return
	_apply_frame_state(_frame_base_border, Color(0, 0, 0, 0.55), 6)


func is_card_in_hand() -> bool:
	if get_parent() is HandZone:
		return true
	else:
		return false


func show_card_in_hand() -> void:
	card_being_showed = true
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	z_index = 999

	#Lifts the card a bit
	# Use initial_position_before_showing_card as the base reference so the target
	# is correct even when called mid-hide animation (where global_position is between
	# the shown and rest positions).
	var viewport_rect: Rect2 = get_viewport().get_visible_rect()
	var card_bg_offset: Vector2 = card_background.global_position - global_position
	var base_card_bg_bottom: float = initial_position_before_showing_card.y + card_bg_offset.y + get_card_screen_size().y
	var overflow_bottom: float = base_card_bg_bottom - viewport_rect.end.y
	var target_final_pos = initial_position_before_showing_card - Vector2(0, overflow_bottom * 1.1)
	tween.tween_property(self , "global_position", target_final_pos, AnimationConfig.t(0.2))
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	
	#await tween.finished
	#z_index = 999
	

func hide_showed_card_in_hand() -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()

	#Goes back to the original Y position (X is handled by the spread system)
	tween.tween_property(self , "global_position:y", initial_position_before_showing_card.y, AnimationConfig.t(0.2))
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	
	#Goes back to the original scale before showing it
	#tween.tween_property(card_root, "scale", Vector2(1.0, 1.0), 0.2)
	#tween.set_trans(Tween.TRANS_SINE)
	#tween.set_ease(Tween.EASE_IN)
	
	#await tween.finished
	z_index = card_z_index_before_showing
	card_being_showed = false


func pulse_card() -> Tween:
	tween = PulseConfig.play(card_root, PulseConfig.CARD_SCALE)
	return tween


func _on_area_2d_mouse_entered() -> void:
	card_hovered.emit(self )


func _on_area_2d_mouse_exited() -> void:
	card_unhovered.emit(self )


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("left_click") && self == card_interaction_manager.preselected_card:
		start_drag(event.position)
	elif event.is_action_released("left_click"):
		stop_drag()


func start_drag(_mouse_pos: Vector2) -> void:
	if tween and tween.is_running():
		tween.kill()
	card_being_showed = false
	global_position = initial_position_before_showing_card
	is_dragging = true
	#drag_offset = mouse_pos - global_position
	drag_offset = get_card_screen_size() / 2
	z_index = 999
	card_drag_started.emit(self )
	

func stop_drag() -> void:
	if not is_dragging:
		return
	is_dragging = false
	#z_index = 0
	card_drag_ended.emit(self )


func _on_card_playable_area_area_entered(area: Area2D) -> void:
	if not is_dragging:
		return
	var potential_card = area.get_parent().get_parent()
	if potential_card is Card and potential_card.current_slot != null:
		return
	if area.is_in_group("SlotZone"):
		release_zone = area
		var slot: Slot = area.get_parent().get_parent()
		if slot.is_crossed:
			highlight_forbidden()
		else:
			highlight2()
	elif area.is_in_group("HandZone"):
		release_zone = area


func _on_card_playable_area_area_exited(area: Area2D) -> void:
	if not is_dragging:
		return
	var potential_card = area.get_parent().get_parent()
	if potential_card is Card and potential_card.current_slot != null:
		return
	if release_zone == area:
		highlight()
		release_zone = default_release_zone
