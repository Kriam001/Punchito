@tool
extends Node2D
class_name ShopCardSlot

signal purchased

@export var cost: int = 10:
	set(v):
		cost = v
		if _cost_label: _cost_label.text = "%d screws" % cost

const CARD_W: float = 176.0
const CARD_H: float = 240.0

var _frame: Panel
var _placeholder_label: Label
var _cost_label: Label
var _hover_rect: ColorRect
var _card: Card = null
var is_sold: bool = false


func _ready() -> void:
	_build_visual()
	if not Engine.is_editor_hint():
		_hover_rect.mouse_entered.connect(_on_hover_rect_mouse_entered)
		_hover_rect.mouse_exited.connect(_on_hover_rect_mouse_exited)
		_hover_rect.gui_input.connect(_on_hover_rect_gui_input)


func _build_visual() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.9)
	style.border_color = Color(0.35, 0.38, 0.48, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.anti_aliasing = true
	_frame = Panel.new()
	_frame.size = Vector2(CARD_W, CARD_H)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_theme_stylebox_override("panel", style)
	add_child(_frame)

	_placeholder_label = Label.new()
	_placeholder_label.text = "Card"
	_placeholder_label.size = Vector2(CARD_W, CARD_H)
	_placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_placeholder_label.add_theme_color_override("font_color", Color(0.35, 0.35, 0.4, 1.0))
	_placeholder_label.add_theme_font_size_override("font_size", 14)
	_placeholder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_placeholder_label)

	_cost_label = Label.new()
	_cost_label.text = "%d screws" % cost
	_cost_label.size = Vector2(CARD_W, 20.0)
	_cost_label.position = Vector2(0.0, CARD_H + 6.0)
	_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	_cost_label.add_theme_font_size_override("font_size", 14)
	_cost_label.add_theme_constant_override("outline_size", 3)
	_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cost_label)

	# Transparent rect on top — captures all mouse events for this slot.
	_hover_rect = ColorRect.new()
	_hover_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_hover_rect.position = Vector2.ZERO
	_hover_rect.size = Vector2(CARD_W, CARD_H)
	_hover_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_hover_rect.z_as_relative = false
	_hover_rect.z_index = 5
	add_child(_hover_rect)


func populate(card: Card) -> void:
	_placeholder_label.visible = false
	_card = card
	add_child(card)
	move_child(card, get_child_count() - 2)  # keep hover rect on top
	card.set_interaction_enabled(false)
	card.position = Vector2.ZERO


func _on_hover_rect_mouse_entered() -> void:
	if is_sold or _card == null:
		return
	_card.highlight()
	_card.show_keyword_tooltip()


func _on_hover_rect_mouse_exited() -> void:
	if is_sold or _card == null:
		return
	_card.unhighlight()
	_card.hide_keyword_tooltip()


func _on_hover_rect_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if is_sold or _card == null:
		return
	if GameState.screws < cost:
		return
	is_sold = true
	AudioManager.play_sfx("card_place")
	GameState.screws -= cost
	GameState.add_card(_card.scene_path)
	_card.unhighlight()
	_card.highlight2()
	_cost_label.text = "Added to deck!"
	_cost_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45, 1.0))
	purchased.emit()


func get_card() -> Card:
	return _card


func get_slot_size() -> Vector2:
	return Vector2(CARD_W, CARD_H)
