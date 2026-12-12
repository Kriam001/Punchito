extends CanvasLayer
class_name DebugCombatPanel

# Debug tools for the combat screen (buttons on the left of combat_ui).
# A panel on the left side, so the fight stays visible while you change things.
# It stays open until closed and redraws after every change.
#   Mode.STATUS      → give or remove any status on the player or the enemy
#                      (plus shield, Break, Strength, damage, heal, stagger).
#   Mode.SLOT_STATUS → burn, power, lock or rewire any slot; ports and chip.
#   Mode.SLOTS       → add any slot type, remove slots, change their type, reorder.
# Changes only last for this combat (GameState is not touched).

enum Mode { STATUS, SLOT_STATUS, SLOTS }

const PANEL_POS := Vector2(8, 8)
const PANEL_SIZE := Vector2(470, 704)
const TYPE_NAMES := ["ARM", "LEG", "HEAD", "ACC", "NONE"]

var mode: int = Mode.STATUS
var combat_ui: Node = null

var _on_enemy := true
var _slot_idx := 0
var _x_spin: SpinBox
var _turns_spin: SpinBox
var _next_turn: CheckBox
var _body: VBoxContainer


func _ready() -> void:
	layer = 40
	_build_frame()
	_refresh()


func _player() -> Player:
	return combat_ui.get_node("Player")


func _enemy() -> Enemy:
	return combat_ui.get_node_or_null("Enemy")


func _zone() -> CommandZone:
	return combat_ui.get_node("CommandZone")


# ── Frame ─────────────────────────────────────────────────────────────────────

func _build_frame() -> void:
	# Blocks clicks on the rest of the screen while the panel is open.
	var blocker := ColorRect.new()
	blocker.color = Color(0, 0, 0, 0.25)
	blocker.size = Vector2(1280, 720)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(blocker)

	var panel := PanelContainer.new()
	panel.position = PANEL_POS
	panel.size = PANEL_SIZE
	panel.add_theme_stylebox_override("panel", UIStyle.tooltip_style(Color(1.0, 0.6, 0.2)))
	add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = ["Statuses (DEBUG)", "Slot statuses (DEBUG)", "Edit slots (DEBUG)"][mode]
	title.add_theme_font_size_override("font_size", 20)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "✕"
	close.pressed.connect(queue_free)
	header.add_child(close)
	vbox.add_child(HSeparator.new())

	if mode != Mode.SLOTS:
		var nums := HBoxContainer.new()
		nums.add_theme_constant_override("separation", 6)
		vbox.add_child(nums)
		_x_spin = _spin(nums, "X", 0, 99, 2)
		_turns_spin = _spin(nums, "Turns", -1, 20, 2)
		if mode == Mode.STATUS:
			_next_turn = CheckBox.new()
			_next_turn.text = "Next turn"
			nums.add_child(_next_turn)
		var hint := Label.new()
		hint.text = "Turns -1 = until removed. Locked: turns 0 = permanent." if mode == Mode.SLOT_STATUS \
				else "Turns -1 = until removed. Next turn: starts on the holder's next turn."
		hint.add_theme_font_size_override("font_size", 12)
		hint.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD
		vbox.add_child(hint)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	scroll.add_child(_body)


func _spin(parent: Node, label: String, lo: int, hi: int, val: int) -> SpinBox:
	var l := Label.new()
	l.text = label
	parent.add_child(l)
	var s := SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.value = val
	s.custom_minimum_size = Vector2(80, 0)
	parent.add_child(s)
	return s


func _x() -> int:
	return int(_x_spin.value)


func _turns() -> int:
	return int(_turns_spin.value)


func _section(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color(1.0, 0.78, 0.4))
	_body.add_child(l)


func _flow() -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 6)
	f.add_theme_constant_override("v_separation", 6)
	_body.add_child(f)
	return f


func _button(parent: Node, text: String, cb: Callable, col: Color = Color.WHITE, pressed := false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	if col != Color.WHITE:
		b.add_theme_color_override("font_color", col)
	if pressed:
		b.toggle_mode = true
		b.button_pressed = true
	b.pressed.connect(func():
		cb.call()
		_refresh.call_deferred())
	parent.add_child(b)
	return b


# Parts are named with their icon (PartIcons), never with letters. NOTHING = "—".
func _part_icon(b: Button, t: int) -> void:
	b.tooltip_text = TYPE_NAMES[t]
	if t >= 4:
		b.text += "—"
		return
	b.icon = PartIcons.texture(t)
	b.expand_icon = false
	if b.text != "":
		b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT   # "Rewire → ✊", "+ ✊", "2 ✊"
	b.add_theme_constant_override("icon_max_width", 22)
	var c := PartIcons.icon_color(t)
	for st in ["icon_normal_color", "icon_pressed_color", "icon_focus_color"]:
		b.add_theme_color_override(st, c)
	b.add_theme_color_override("icon_hover_color", c.lightened(0.3))
	b.add_theme_color_override("icon_hover_pressed_color", c.lightened(0.3))


func _refresh() -> void:
	if _body == null:
		return
	for c in _body.get_children():
		c.queue_free()
	match mode:
		Mode.STATUS:
			_build_status()
		Mode.SLOT_STATUS:
			_build_slot_status()
		Mode.SLOTS:
			_build_slots()


# ── Statuses on the player or the enemy ───────────────────────────────────────

func _holder() -> Node:
	return _enemy() if _on_enemy else _player()


func _build_status() -> void:
	var who := _flow()
	_button(who, "Player", func(): _on_enemy = false, Color(0.5, 0.85, 1.0), not _on_enemy)
	_button(who, "Enemy", func(): _on_enemy = true, Color(1.0, 0.5, 0.5), _on_enemy)
	var holder := _holder()
	if holder == null:
		_section("No enemy right now.")
		return

	_section("Add status (uses X and Turns)")
	var f := _flow()
	var defs := {
		"Momentum": func(): return MomentumStatus.new(_x(), _turns()),
		"Fortified": func():
			var s := FortifiedStatus.new()
			s.duration = _turns()
			return s,
		"Evade": func(): return EvadeStatus.new(maxi(1, _x())),
		"Plating": func(): return PlatingStatus.new(_x(), _turns()),
		"Thorns": func(): return ThornsStatus.new(_x(), _turns()),
		"Fury": func(): return FuryStatus.new(_x(), _turns()),
		"Weakened": func(): return WeakenedStatus.new(_turns()),
		"Exposed": func(): return ExposedStatus.new(_turns()),
		"Stunned": func(): return StunnedStatus.new(maxi(1, _turns())),
	}
	if not _on_enemy:
		defs["Short-circuit"] = func(): return ShortCircuitStatus.new(maxi(1, _turns()))
	for n in defs:
		var make: Callable = defs[n]
		_button(f, n, func(): _add_status(make.call()))

	_section("Other (uses X)")
	var g := _flow()
	_button(g, "Shield +X", func(): holder.gain_shield(_x()))
	_button(g, "Break", func(): holder.break_shield())
	_button(g, "Strength +X", func(): holder.gain_strength(_x()))
	_button(g, "Strength -X", func(): holder.gain_strength(-_x()))
	_button(g, "Damage X", func(): holder.take_status_damage(_x()))
	_button(g, "Heal X", func(): _heal(holder, _x()))
	if _on_enemy:
		_button(g, "Stagger +X%", func(): holder.add_stagger(_x()))
		_button(g, "Stagger 0", func():
			holder.stagger = 0
			holder._update_stagger_bar())
	else:
		_button(g, "Draw +X next turn", func(): holder.add_draw_next_turn(_x()))

	_section("Current statuses (click to remove)")
	var cur := _flow()
	var list: StatusList = holder.statuses
	if list.active.is_empty() and list.pending.is_empty():
		var none := Label.new()
		none.text = "None"
		cur.add_child(none)
	for s in list.active:
		var st: Status = s
		_button(cur, "✕ " + st.get_title(), func(): _remove_status(holder, st.status_name), st.color)
	for s in list.pending:
		var st2: Status = s
		_button(cur, "✕ %s (next turn)" % st2.get_title(), func():
			list.pending.erase(st2)
			holder.refresh_statuses(), st2.color)


func _add_status(s: Status) -> void:
	var holder := _holder()
	if not holder.add_status(s, _next_turn.button_pressed):
		holder.float_status_text("CAN'T", Color(1, 0.4, 0.4))
	if holder is Enemy:
		holder._update_intention_display()


func _remove_status(holder: Node, status_name: String) -> void:
	if status_name == "Strength":
		holder._base_strength = 0
		holder.statuses.remove(holder, "Strength")
		holder.refresh_statuses()
	else:
		holder.remove_status(status_name)
	if holder is Enemy:
		holder._update_intention_display()


func _heal(holder: Node, amount: int) -> void:
	if holder is Enemy:
		holder.enemy_heal(amount)
	else:
		var p: Player = holder
		p.player_current_hp = mini(p.player_current_hp + amount, p.player_initial_hp)
		p.update_player_hp_display()


# ── Slot statuses ─────────────────────────────────────────────────────────────

func _slot_buttons(parent: Node, selected: int, cb: Callable) -> void:
	var slots := _zone().get_slots_in_command_zone()
	for i in range(slots.size()):
		var idx := i
		var b := _button(parent, "%d " % (i + 1), func(): cb.call(idx), Color.WHITE, i == selected)
		_part_icon(b, slots[i].slot_type)


func _build_slot_status() -> void:
	var slots := _zone().get_slots_in_command_zone()
	if slots.is_empty():
		_section("No slots.")
		return
	_slot_idx = clampi(_slot_idx, 0, slots.size() - 1)
	_section("Slot")
	_slot_buttons(_flow(), _slot_idx, func(i: int): _slot_idx = i)
	var slot: Slot = slots[_slot_idx]

	_section("Add (uses X and Turns)")
	var f := _flow()
	_button(f, "Burn +X", func(): slot.apply_burn(maxi(1, _x())), Color(1.0, 0.6, 0.3))
	_button(f, "Powered", func():
		if not slot.has_upgrade(Types.SlotUpgrade.POWERED):
			slot.add_upgrade(Types.SlotUpgrade.POWERED), Color(0.75, 0.6, 1.0))
	_button(f, "Locked (Turns)", func(): slot.apply_disabled(maxi(0, _turns())), Color(1.0, 0.45, 0.45))
	var r := _flow()
	for t in [Types.CardSlotType.ARM, Types.CardSlotType.LEG, Types.CardSlotType.HEAD]:
		var tt: int = t
		_part_icon(_button(r, "Rewire → ", func(): _rewire(slot, tt), Color(0.5, 1.0, 0.8)), tt)

	_section("Remove")
	var g := _flow()
	_button(g, "Burn", func():
		slot.burn_amount = 0
		slot.remove_upgrade(Types.SlotUpgrade.BURNED))
	_button(g, "Powered", func(): slot.remove_upgrade(Types.SlotUpgrade.POWERED))
	_button(g, "Locked", func():
		slot.disabled_turns = 0
		slot.remove_upgrade(Types.SlotUpgrade.DISABLED))
	_button(g, "Rewire", func(): slot.end_rewire())
	_button(g, "All", func():
		slot.burn_amount = 0
		slot.disabled_turns = 0
		slot.clear_upgrades())

	_section("Chip ports")
	var p := _flow()
	_button(p, "Port +1", func():
		slot.port_count += 1
		slot._rebuild_port_visuals())
	_button(p, "Port -1", func():
		slot.port_count = maxi(1, slot.port_count - 1)
		slot._rebuild_port_visuals())
	if slot.equipped_chip:
		_button(p, "Unplug " + slot.equipped_chip.chip_name, func(): slot.unplug_chip())

	var state := Label.new()
	var names: Array = []
	for u in slot.upgrades:
		names.append(Types.SlotUpgrade.keys()[u])
	state.text = "Now: %s%s" % [", ".join(names) if not names.is_empty() else "no status",
			"  (burn %d)" % slot.burn_amount if slot.burn_amount > 0 else ""]
	state.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
	state.autowrap_mode = TextServer.AUTOWRAP_WORD
	_body.add_child(state)


# Rewires the slot to the chosen type (apply_rewire picks one at random).
func _rewire(slot: Slot, t: int) -> void:
	var base: int = slot.original_slot_type if slot.is_rewired() else slot.slot_type
	if base == t:
		slot.end_rewire()
		return
	if not slot.is_rewired():
		slot.original_slot_type = slot.slot_type
		slot.upgrades.append(Types.SlotUpgrade.REWIRED)
	slot.rewired_turns = maxi(1, _turns())
	slot.slot_type = t
	slot.update_slot_display()
	slot.update_upgrades_display()


# ── Slot editor ───────────────────────────────────────────────────────────────

func _build_slots() -> void:
	var zone := _zone()
	var slots := zone.get_slots_in_command_zone()
	_section("Slots, left to right (max %d)" % _player().player_max_slots)
	for i in range(slots.size()):
		var slot: Slot = slots[i]
		var idx := i
		var row := _flow()
		var num := Label.new()
		num.text = "%d." % (i + 1)
		num.custom_minimum_size = Vector2(22, 0)
		row.add_child(num)
		var base: int = slot.original_slot_type if slot.is_rewired() else slot.slot_type
		for t in range(TYPE_NAMES.size()):
			var tt := t
			# Part icons instead of words, so a whole slot fits on one line.
			var tb := _button(row, "", func(): _set_slot_type(slot, tt), Color.WHITE, t == base)
			_part_icon(tb, t)
			tb.custom_minimum_size = Vector2(44, 34)
		_button(row, "◀", func(): _move_slot(idx, -1))
		_button(row, "▶", func(): _move_slot(idx, 1))
		_button(row, "✕", func(): _remove_slot(slot), Color(1.0, 0.45, 0.45))
		row.add_theme_constant_override("h_separation", 5)
		_body.add_child(HSeparator.new())

	_section("Add a slot")
	var add := _flow()
	for t in range(TYPE_NAMES.size()):
		var tt := t
		_part_icon(_button(add, "+ ", func(): _add_slot(tt)), tt)

	var note := Label.new()
	note.text = "A removed slot's card goes back to the hand. Only for this combat."
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_body.add_child(note)


func _set_slot_type(slot: Slot, t: int) -> void:
	slot.end_rewire()
	slot.slot_type = t
	slot.update_slot_display()


func _move_slot(idx: int, dir: int) -> void:
	var zone := _zone()
	var slots := zone.get_slots_in_command_zone()
	var to := idx + dir
	if to < 0 or to >= slots.size():
		return
	# Slots are the zone's only Slot children: swap their child positions.
	zone.move_child(slots[idx], slots[to].get_index())
	zone.update_command_zone_positions()


func _remove_slot(slot: Slot) -> void:
	var zone := _zone()
	var card := slot.get_command_card()
	if card:
		var hand: HandZone = combat_ui.get_node("HandZone")
		var from := card.global_position + card.get_card_screen_size() / 2.0
		slot.command_card = null
		card.current_slot = null
		card.get_parent().remove_child(card)
		hand.add_card_to_hand_animated(card, from)
	zone.remove_child(slot)
	slot.queue_free()
	zone.update_command_zone_positions()


func _add_slot(t: int) -> void:
	var zone := _zone()
	if zone.get_slots_in_command_zone().size() >= _player().player_max_slots:
		return
	var slot: Slot = combat_ui.get_node("SlotManager").create_slot(t)
	zone.add_slot_to_command_zone(slot)
