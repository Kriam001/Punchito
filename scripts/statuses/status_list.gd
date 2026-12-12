extends RefCounted
class_name StatusList

# The statuses carried by one fighter (Player or Enemy), plus the ones waiting
# to start on its next turn. Player and Enemy each own one and wrap it in the
# shared status API; this class does not refresh any display by itself.

var active: Array[Status] = []
var pending: Array[Status] = []  # Start at the beginning of the holder's next turn.


# Returns false if this status can't be carried by the holder.
func add(holder: Node, status: Status, next_turn: bool = false) -> bool:
	if not status.can_apply_to(holder):
		push_warning("%s can't be applied to %s" % [status.status_name, holder.name])
		return false
	if next_turn:
		pending.append(status)
		return true
	var existing := get_status(status.status_name)
	if existing:
		existing.merge(status)
		return true
	active.append(status)
	status.on_applied(holder)
	return true


func remove(holder: Node, status_name: String) -> bool:
	for i in range(active.size()):
		if active[i].status_name == status_name:
			var s := active[i]
			active.remove_at(i)
			s.on_removed(holder)
			return true
	return false


func get_status(status_name: String) -> Status:
	for s in active:
		if s.status_name == status_name:
			return s
	return null


func has(status_name: String) -> bool:
	return get_status(status_name) != null


func get_stacks(status_name: String) -> int:
	var s := get_status(status_name)
	return s.stacks if s else 0


func clear(holder: Node) -> void:
	for s in active.duplicate():
		remove(holder, s.status_name)
	pending.clear()


# Start of the holder's turn: pending statuses become active.
func activate_pending(holder: Node) -> void:
	var waiting := pending.duplicate()
	pending.clear()
	for s in waiting:
		add(holder, s)


func keeps_shield(holder: Node) -> bool:
	for s in active:
		if s.keeps_shield(holder):
			return true
	return false


func turn_start(holder: Node) -> void:
	for s in active.duplicate():
		s.on_turn_start(holder)


# End of the holder's turn: hooks, then countdown and removal of expired ones.
func turn_end(holder: Node) -> void:
	for s in active.duplicate():
		s.on_turn_end(holder)
	var expired: Array[String] = []
	for s in active:
		if s.tick():
			expired.append(s.status_name)
	for n in expired:
		remove(holder, n)


# Damage of one of the holder's attacks after its statuses (Weakened…). Never below 0.
func modify_attack_damage(holder: Node, amount: int) -> int:
	for s in active:
		amount = s.modify_attack_damage(holder, amount)
	return maxi(amount, 0)


# Damage of an attack against the holder after its statuses (Exposed…). Never below 0.
func modify_incoming_attack_damage(holder: Node, amount: int) -> int:
	for s in active:
		amount = s.modify_incoming_attack_damage(holder, amount)
	return maxi(amount, 0)


# An attack is about to hit the holder. Returns false if it was evaded.
# If it lands, on_attacked hooks run (Thorns…).
func process_incoming_attack(holder: Node, attacker: Node) -> bool:
	for s in active.duplicate():
		if s.try_evade(holder, attacker):
			return false
	for s in active.duplicate():
		s.on_attacked(holder, attacker)
	return true


# Draws the statuses. With icon_row: one icon per status in the row, left to
# right (StatusIcon), and the container shows the panel of the hovered one only.
# Without it: one panel per status in the container.
func render(container: Container, icon_row: Container = null) -> void:
	if container == null:
		return
	for child in container.get_children():
		child.queue_free()
	if icon_row == null:
		for s in active:
			container.add_child(_make_panel(s.get_title(), s.get_description(), s.color))
		for s in pending:
			container.add_child(_make_panel(s.status_name + " (next turn)", s.get_description(), s.color))
		return
	for child in icon_row.get_children():
		child.queue_free()
	for s in active:
		_add_icon(container, icon_row, s, false)
	for s in pending:
		_add_icon(container, icon_row, s, true)


static func _add_icon(container: Container, icon_row: Container, s: Status, is_pending: bool) -> void:
	var icon := StatusIcon.make(s, is_pending)
	icon_row.add_child(icon)
	var title := s.status_name + " (next turn)" if is_pending else s.get_title()
	icon.mouse_entered.connect(func() -> void:
		for child in container.get_children():
			child.queue_free()
		container.add_child(_make_panel(title, s.get_description(), s.color)))
	icon.mouse_exited.connect(func() -> void:
		for child in container.get_children():
			child.queue_free())


static func _make_panel(title_text: String, desc_text: String, col: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.keyword_style(col))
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
	title.text = title_text
	title.add_theme_color_override("font_color", col)
	title.add_theme_font_size_override("font_size", UIConfig.STATUS_TITLE_FONT_SIZE)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title)

	var desc := Label.new()
	desc.text = desc_text
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(110, 0)
	desc.add_theme_font_size_override("font_size", UIConfig.STATUS_DESC_FONT_SIZE)
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(desc)
	return panel
